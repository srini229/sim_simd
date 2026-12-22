// Copyright (c) 2026 S Ramprasath
// Distributed under the Boost Software License, Version 1.0 (see the file LICENSE).
// SPDX-License-Identifier: BSL-1.0
// sim: the error metrics of a miter, by simulating every input assignment
// with the SIMD instructions of the machine it runs on. One file, all four
// metrics, one thread unless more are asked for.
//
//   sim <miter.cnf>               clauses of the gates, "c input_x <variables>" and
//                                 "c <variable> e<k>" lines
//   sim <miter.v> <gates.genlib>  a netlist of the library's gates, named connections;
//                                 its outputs are the bits of e, the last one the sign
//
// The circuit becomes an and-inverter graph, whichever file it comes from.
// The graph is covered with cuts that are one instruction each on the target:
//   AVX2      and, or, xor, andn on 256 assignments (two inputs each)
//   AVX-512   vpternlogq, any function of three inputs, on 512 assignments
//   NEON      and, orr, eor, bic, orn and bsl (a multiplexer) on 128 assignments,
//             and eor3 and bcax where the CPU has the SHA3 extension
// A result may be in inverted form, the inversion folded into the
// instructions that read it. The instructions are written as machine code into executable
// memory, values in registers, the one read furthest ahead spilled first.
// The error is formed bit-sliced from the outputs.
//
// The cache: the assignments are taken a register at a time, in the order of
// a counter, and a value changes only when an input it depends on does. The
// instructions are split into groups by the inputs they depend on. A group
// runs when one of those changed, which for most is far from every register;
// where its inputs take the same values again and again, what it computed the
// first time is kept in a table and copied back (see schedule). The error bits
// are still read for every register.
//
// Environment: SIM_THREADS=<t> splits the blocks over t threads (default 1);
// each thread has its own values and totals, the code is shared, and the
// counts do not depend on t. SIM_CACHE=0 switches the cache off (every
// instruction then runs for every register, or block); SIM_CACHE_MB, the
// memory the tables may take (1024; 0: no tables; with more than one thread
// there are none); SIM_CACHE_SCHEDULE=1 prints the schedule (2: every instruction too).
// SIM_PAIRS=1 takes the sums of |e| and e^2 from the counts of pairs of error
// bits also on a processor with GFNI, where they come from digits of seven bits,
// or from the pairs in the blocks where few bits of the error are set (0: from
// the digits in every block; 2: from the pairs in every block).
// SIM_INSIDE=<w>: the inputs inside a register are input w and those after it
// (0: the first ones of the file). Without it, or with a negative w, a trial
// chooses them where the run is long enough to pay for it (see inside_trial).
//
// sim --asm <out.s> <files> also writes the code as an assembly file: every
// instruction with its bytes, with what it computes on the signals of the
// file, and with the gates of the file (their lines) that it stands for. The
// file is for reading and checking; an assembler makes the same bytes of it.
//
// build: g++ -std=c++17 -O3 -march=native -pthread -o sim sim.cc   (x86-64 or AArch64; -mcpu=native there)
//        -DNO_AVX512 keeps to AVX2, -DNO_SHA3 to the base NEON instructions
//        -DSCHEDULE_COSTS=... sets what the schedule counts (see SCHEDULE_COSTS); '0,0,0,0,-1e30' takes every table
#include <algorithm>
#include <array>
#include <chrono>
#include <climits>
#include <cmath>
#include <cstdarg>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <functional>
#include <iostream>
#include <iterator>
#include <map>
#include <queue>
#include <sstream>
#include <string>
#include <thread>
#include <unordered_map>
#include <vector>
#include <dlfcn.h>
#include <sys/mman.h>
#include <poll.h>
#include <signal.h>
#include <sys/wait.h>
#include <unistd.h>
#if defined(__x86_64__)
#include <immintrin.h>
#endif
#if defined(__aarch64__) && defined(__linux__)
#include <sys/auxv.h>
#endif
#ifdef __APPLE__
#include <libkern/OSCacheControl.h>
#include <pthread.h>
#include <sys/sysctl.h>
#endif

typedef unsigned __int128 u128;

[[noreturn]] static void die(const std::string &why)
{
	std::cerr << "sim: " << why << "\n";
	std::exit(1);
}

// the six inputs of a truth table: bit r of X[j] is bit j of r
static const uint64_t X[6] = {0xAAAAAAAAAAAAAAAAull, 0xCCCCCCCCCCCCCCCCull, 0xF0F0F0F0F0F0F0F0ull,
							  0xFF00FF00FF00FF00ull, 0xFFFF0000FFFF0000ull, 0xFFFFFFFF00000000ull};

// The listing asked for with --asm, or none. What is kept for it alone (the
// names and the lines of the file) is kept only when it is asked for.
static FILE *asm_out = nullptr;
#if defined(__x86_64__)
static const char *const remark = "#", *const values_reg = "%rdi"; // where a comment starts; the register of the values' memory
#else
static const char *const remark = "//", *const values_reg = "x0";
#endif

static std::string fmt(const char *f, ...)
{
	char b[160];
	va_list a;
	va_start(a, f);
	vsnprintf(b, sizeof b, f, a);
	va_end(a);
	return b;
}

// In the listing a value is called by the signal of the file that it is, and
// ~ in front of a name is the complement.
static std::string flip(const std::string &s) { return s[0] == '~' ? s.substr(1) : "~" + s; }

// A formula for the listing: the function tt of k <= 3 named values, value j
// being bit j of the row. The shortest of: one operation on two values, two
// operations on three, a majority; failing those, s ? f : g with f and g on
// the other two values.
static std::string formula(int tt, int k, const std::string *nm)
{
	const int mask = (1 << (1 << k)) - 1;
	static const char *const sym[3] = {" & ", " | ", " ^ "};
	auto op2 = [](int op, int a, int b) { return op == 0 ? a & b : op == 1 ? a | b : a ^ b; };
	auto var = [&](int j, int neg) { return (int)(neg ? ~X[j] : X[j]) & mask; };
	auto lit = [&](int j, int neg) { return neg ? flip(nm[j]) : nm[j]; };
	tt &= mask;
	if (tt == 0 || tt == mask) return tt ? "1" : "0";
	std::string best;
	auto offer = [&](const std::string &s) {
		if (best.empty() || s.size() < best.size()) best = s;
	};
	for (int a = 0; a < k; ++a)
	{
		for (int n = 0; n < 2; ++n)
			if (tt == var(a, n)) return lit(a, n);
		for (int b = a + 1; b < k; ++b)
			for (int op = 0; op < 3; ++op)
				for (int n = 0; n < (op == 2 ? 2 : 4); ++n)
				{
					const int f = op2(op, var(a, n & 1), var(b, n >> 1));
					const std::string s = lit(a, n & 1) + sym[op] + lit(b, n >> 1);
					if (f == tt) offer(s);
					if (k < 3) continue;
					const int c = 3 - a - b;
					for (int o = 0; o < 3; ++o)
						for (int m = 0; m < 4; ++m) // bit 0: the first two complemented; bit 1: the third
							if (op2(o, m & 1 ? ~f & mask : f, var(c, m >> 1)) == tt)
								offer((m & 1 ? "~(" + s + ")" : o == op ? s : "(" + s + ")") + sym[o] + lit(c, m >> 1));
				}
	}
	if (k < 3) return best;
	for (int n = 0; n < 8; ++n)
	{
		const int a = var(0, n & 1), b = var(1, n >> 1 & 1), c = var(2, n >> 2);
		if (((a & b) | (a & c) | (b & c)) == tt) offer("maj(" + lit(0, n & 1) + ", " + lit(1, n >> 1 & 1) + ", " + lit(2, n >> 2) + ")");
	}
	if (!best.empty()) return best;
	for (int s = 0; s < 3; ++s)
	{
		const int p = s == 0, q = s == 2 ? 1 : 2;
		int f[2] = {0, 0};
		for (int r = 0; r < 8; ++r) f[r >> s & 1] |= (tt >> r & 1) << ((r >> p & 1) | (r >> q & 1) << 1);
		const std::string two[2] = {nm[p], nm[q]};
		auto part = [&](int t) {
			const std::string x = formula(t, 2, two);
			return x.find(' ') == std::string::npos ? x : "(" + x + ")";
		};
		const bool inv = nm[s][0] == '~';
		offer((inv ? flip(nm[s]) : nm[s]) + " ? " + part(f[!inv]) + " : " + part(f[inv]));
	}
	return best;
}

// And-inverter graph. A literal is 2 * node + inverted; node 0 is the
// constant 0, so literal 0 is false and 1 true. A node's fanins come before
// it, and no two nodes are the AND of the same literals.
struct Aig
{
	std::vector<std::array<int, 2>> fan{{0, 0}}; // fanin literals; {0, 0} for the constant and the inputs
	std::vector<int> ins;                        // the input nodes
	std::unordered_map<uint64_t, int> known;
	std::vector<int> from{-1}; // for the listing: the gate of the file (Miter::src) that first made each node
	int cur = -1;              // the gate that is being read

	int input()
	{
		ins.push_back(fan.size());
		fan.push_back({0, 0}), from.push_back(-1);
		return 2 * ins.back();
	}
	int And(int a, int b)
	{
		if (a > b) std::swap(a, b);
		if (a == 0 || (a ^ b) == 1) return 0;
		if (a == 1 || a == b) return b;
		auto [it, fresh] = known.try_emplace((uint64_t)a << 32 | b, 2 * (int)fan.size());
		if (fresh) fan.push_back({a, b}), from.push_back(cur);
		return it->second;
	}
	// the function of k <= 6 literals with truth table tt (bit r: its value
	// when in[j] is bit j of r), split on the last literal
	int func(uint64_t tt, const int *in, int k)
	{
		if (k == 0) return tt & 1;
		const int h = 1 << (k - 1);
		const uint64_t m = (1ull << h) - 1, f0 = tt & m, f1 = (tt >> h) & m;
		const int x = in[k - 1];
		if (f0 == f1) return func(f0, in, k - 1);
		if (f0 == 0) return And(x, func(f1, in, k - 1));
		if (f1 == 0) return And(x ^ 1, func(f0, in, k - 1));
		if (f0 == m) return And(x, func(f1, in, k - 1) ^ 1) ^ 1;
		if (f1 == m) return And(x ^ 1, func(f0, in, k - 1) ^ 1) ^ 1;
		const int lo = func(f0, in, k - 1), hi = f1 == (~f0 & m) ? lo ^ 1 : func(f1, in, k - 1);
		return And(And(x, hi) ^ 1, And(x ^ 1, lo) ^ 1) ^ 1; // x ? hi : lo
	}
};

struct Miter
{
	Aig g;
	std::vector<int> e; // the literal of each bit of e, least significant first; the last one is the sign
	int n_inputs = 0;   // of the circuits, those the miter never reads included

	// For the listing: the file; each of its gates, with its lines; and the
	// signal that each node is, with ~ where the signal is the complement.
	struct Gate
	{
		int line, last;
		std::string what;
	};
	std::string file;
	std::vector<Gate> src;
	std::vector<std::string> label;
	std::unordered_multimap<int, int> drives; // the gates whose output is a node (or its complement) that an earlier gate made
	void call(int lit, const std::string &name)
	{
		label.resize(g.fan.size());
		if (lit > 1 && label[lit >> 1].empty()) label[lit >> 1] = (lit & 1 ? "~" : "") + name;
	}
};

// A CNF: each variable that is not an input is a gate, its truth table read
// from the clauses that link it to variables already known.
static Miter read_cnf(const char *path)
{
	std::ifstream f(path);
	if (!f) die(std::string("cannot open ") + path);
	Miter m;
	int nv = 0, n_outputs = -1;
	std::vector<std::vector<int>> clauses;
	std::vector<int> inputs, evar, epos, at; // at: the line of each clause
	int number = 0;
	for (std::string line; std::getline(f, line);)
	{
		++number;
		std::istringstream ss(line);
		std::string t, e;
		int v;
		if (line.rfind("c input_", 0) == 0)
			for (ss >> t >> t; ss >> v;) inputs.push_back(v);
		else if (line.rfind("c n_outputs", 0) == 0) ss >> t >> t >> n_outputs;
		else if (line.rfind("c n_inputs", 0) == 0) ss >> t >> t >> m.n_inputs;
		else if (line[0] == 'c')
		{
			if (ss >> t >> v >> e && e.size() > 1 && e[0] == 'e' && std::isdigit(e[1]))
				evar.push_back(v), epos.push_back(std::stoi(e.substr(1)));
		}
		else if (line[0] == 'p') ss >> t >> t >> nv;
		else
		{
			std::vector<int> c;
			for (int l; ss >> l && l;) c.push_back(l);
			if (!c.empty()) clauses.push_back(c), at.push_back(number);
		}
	}
	if (inputs.empty() || evar.empty()) die("the CNF needs \"c input_x <variables>\" and \"c <variable> e<k>\" lines");
	std::vector<std::vector<int>> occ(nv + 1);
	for (size_t i = 0; i < clauses.size(); ++i)
		for (int l : clauses[i])
		{
			if (std::abs(l) > nv) die("a literal past the variables of the p line");
			occ[std::abs(l)].push_back(i);
		}
	std::vector<int> lit(nv + 1, -1); // the literal of each variable, once known
	for (int v : inputs)
	{
		if (v < 1 || v > nv) die("an input past the variables of the p line");
		lit[v] = m.g.input();
	}
	m.n_inputs = std::max<int>(m.n_inputs, inputs.size());

	std::vector<char> used(clauses.size(), 0);
	for (bool progress = true; progress;)
	{
		progress = false;
		for (int y = 1; y <= nv; ++y)
		{
			if (lit[y] >= 0 || occ[y].empty()) continue;
			// the clauses over y and known variables, and those variables
			std::vector<int> group, fanin;
			for (int ci : occ[y])
			{
				bool ok = !used[ci];
				for (int l : clauses[ci]) ok = ok && (std::abs(l) == y || lit[std::abs(l)] >= 0);
				if (!ok) continue;
				group.push_back(ci);
				for (int l : clauses[ci])
					if (std::abs(l) != y) fanin.push_back(std::abs(l));
			}
			std::sort(fanin.begin(), fanin.end());
			fanin.erase(std::unique(fanin.begin(), fanin.end()), fanin.end());
			const int k = fanin.size();
			if (group.empty() || k > 6) continue;
			// a gate if every row of the fanins leaves y exactly one value
			uint64_t tt = 0;
			bool gate = true;
			for (int r = 0; r < (1 << k) && gate; ++r)
			{
				bool allowed[2];
				for (int yv = 0; yv < 2; ++yv)
				{
					allowed[yv] = true;
					for (int ci : group)
					{
						bool sat = false;
						for (int l : clauses[ci])
						{
							const int v = std::abs(l);
							const int x = v == y ? yv : (r >> (std::lower_bound(fanin.begin(), fanin.end(), v) - fanin.begin())) & 1;
							sat = sat || x == (l > 0);
						}
						allowed[yv] = allowed[yv] && sat;
					}
				}
				gate = allowed[0] != allowed[1];
				tt |= (uint64_t)allowed[1] << r;
			}
			if (!gate) continue;
			int in[6];
			for (int j = 0; j < k; ++j) in[j] = lit[fanin[j]];
			if (asm_out)
			{
				int lo = INT_MAX, hi = 0;
				for (int ci : group) lo = std::min(lo, at[ci]), hi = std::max(hi, at[ci]);
				m.g.cur = m.src.size();
				m.src.push_back({lo, hi, "x" + std::to_string(y)});
			}
			lit[y] = m.g.func(tt, in, k);
			if (asm_out && m.g.from[lit[y] >> 1] != m.g.cur) m.drives.emplace(lit[y] >> 1, m.g.cur);
			for (int ci : group) used[ci] = 1;
			progress = true;
		}
	}
	for (int y = 1; y <= nv; ++y)
		if (lit[y] < 0 && !occ[y].empty()) die("variable " + std::to_string(y) + " is not a gate of at most 6 inputs");
	if (std::count(used.begin(), used.end(), 0)) die("clauses that are not part of a gate");
	if (asm_out) // variable y is x<y>; the inputs first, as a gate may be a copy of one
	{
		for (int v : inputs) m.call(lit[v], "x" + std::to_string(v));
		for (int y = 1; y <= nv; ++y)
			if (lit[y] >= 0) m.call(lit[y], "x" + std::to_string(y));
	}

	// The sign is the bit at n_outputs - 1 (the highest one without that
	// line). Positions between it and the highest other bit have no variable:
	// they were copies of the sign, which therefore sits just above that bit.
	if (n_outputs < 0) n_outputs = 1 + *std::max_element(epos.begin(), epos.end());
	int top = -1;
	for (int p : epos)
		if (p != n_outputs - 1) top = std::max(top, p);
	m.e.assign(top + 2, 0);
	for (size_t j = 0; j < evar.size(); ++j)
	{
		if (evar[j] < 1 || evar[j] > nv || lit[evar[j]] < 0) die("an error bit that no clause defines");
		m.e[epos[j] == n_outputs - 1 ? top + 1 : epos[j]] = lit[evar[j]];
	}
	return m;
}

struct Cell
{
	std::string out;               // the output pin
	std::vector<std::string> pins; // the input pins, in the order the expression names them
	uint64_t tt = 0;
};

// A genlib library: "GATE <name> <area> <out>=<expression>;" with ! or a
// trailing ' for not, * or & (or nothing) for and, ^ for xor, + or | for or,
// parentheses, CONST0 and CONST1. The PIN lines are skipped.
static std::map<std::string, Cell> read_genlib(const char *path)
{
	std::ifstream f(path);
	if (!f) die(std::string("cannot open ") + path);
	std::string text;
	for (std::string line; std::getline(f, line);) text += line.substr(0, line.find('#')) + "\n";
	std::map<std::string, Cell> lib;
	std::istringstream ss(text);
	for (std::string t, name, area, s; ss >> t;)
	{
		if (t != "GATE") continue;
		ss >> name >> area;
		std::getline(ss, s, ';');
		Cell c;
		size_t p = s.find('=');
		if (p == std::string::npos) die("genlib: gate " + name + " has no expression");
		std::istringstream(s.substr(0, p)) >> c.out;
		++p;
		auto skip = [&] { while (p < s.size() && std::isspace(s[p])) ++p; };
		auto starts_atom = [&] { skip(); return p < s.size() && (s[p] == '!' || s[p] == '(' || std::isalnum(s[p]) || s[p] == '_'); };
		std::function<uint64_t()> atom, product, sum;
		atom = [&]() -> uint64_t {
			uint64_t v;
			skip();
			if (p < s.size() && s[p] == '!') ++p, v = ~atom();
			else if (p < s.size() && s[p] == '(')
			{
				++p, v = sum(), skip();
				if (p == s.size() || s[p++] != ')') die("genlib: gate " + name + ": no closing parenthesis");
			}
			else
			{
				const size_t q = p;
				while (p < s.size() && (std::isalnum(s[p]) || s[p] == '_' || s[p] == '[' || s[p] == ']')) ++p;
				const std::string pin = s.substr(q, p - q);
				if (pin.empty()) die("genlib: gate " + name + ": cannot read its expression");
				if (pin == "CONST0" || pin == "CONST1") v = pin == "CONST1" ? ~0ull : 0;
				else
				{
					size_t j = std::find(c.pins.begin(), c.pins.end(), pin) - c.pins.begin();
					if (j == c.pins.size()) c.pins.push_back(pin);
					if (j >= 6) die("genlib: gate " + name + " has more than 6 inputs");
					v = X[j];
				}
			}
			for (skip(); p < s.size() && s[p] == '\''; skip()) ++p, v = ~v;
			return v;
		};
		product = [&] {
			uint64_t v = atom();
			for (;;)
			{
				skip();
				if (p < s.size() && (s[p] == '*' || s[p] == '&')) ++p, v &= atom();
				else if (starts_atom()) v &= atom();
				else return v;
			}
		};
		sum = [&] {
			uint64_t v = product();
			for (;;)
			{
				skip();
				if (p < s.size() && s[p] == '^') ++p, v ^= product();
				else if (p < s.size() && (s[p] == '+' || s[p] == '|')) ++p, v |= product();
				else return v;
			}
		};
		c.tt = sum();
		skip();
		if (p != s.size()) die("genlib: gate " + name + ": cannot read its expression");
		if (c.pins.size() < 6) c.tt &= (1ull << (1 << c.pins.size())) - 1;
		lib[name] = c;
	}
	if (lib.empty()) die(std::string("no GATE lines in ") + path);
	return lib;
}

// A structural Verilog module: input, output and wire declarations (scalars
// and vectors), instances of the library's gates with named connections, and
// assign between nets or constants. Statements may come in any order.
static Miter read_verilog(const char *path, const std::map<std::string, Cell> &lib)
{
	std::ifstream f(path);
	if (!f) die(std::string("cannot open ") + path);
	const std::string s((std::istreambuf_iterator<char>(f)), std::istreambuf_iterator<char>());
	std::vector<std::string> tok;
	std::vector<int> tline; // the line of each token
	int line = 1;
	size_t counted = 0;
	auto add = [&](size_t q, const std::string &t) {
		for (; counted < q; ++counted) line += s[counted] == '\n';
		tok.push_back(t), tline.push_back(line);
	};
	auto past = [&](size_t p, const char *end) { p = s.find(end, p); return p == std::string::npos ? s.size() : p + std::strlen(end); };
	for (size_t p = 0; p < s.size();)
	{
		const char c = s[p];
		const size_t q = p;
		if (std::isspace(c)) ++p;
		else if (!s.compare(p, 2, "//")) p = past(p, "\n");
		else if (!s.compare(p, 2, "/*")) p = past(p, "*/");
		else if (!s.compare(p, 2, "(*") && s.compare(p, 3, "(*)")) p = past(p, "*)"); // an attribute
		else if (c == '\\') // an escaped name, up to the next blank
		{
			while (p < s.size() && !std::isspace(s[p])) ++p;
			add(q, s.substr(q + 1, p - q - 1));
		}
		else if (std::isalnum(c) || c == '_' || c == '$') // a name or a number such as 1'b0
		{
			while (p < s.size() && (std::isalnum(s[p]) || s[p] == '_' || s[p] == '$' || s[p] == '\'')) ++p;
			add(q, s.substr(q, p - q));
		}
		else add(q, std::string(1, c)), ++p;
	}

	Miter m;
	struct Net
	{
		std::string name;
		int lit = -1, inst = -1, same = -1; // its literal once known; the instance that drives it; the net it is assigned
	};
	struct Inst
	{
		const Cell *cell;
		std::vector<int> pin;
		int line, last;   // its lines in the file
		std::string name; // for the listing: the gate and the instance
	};
	std::vector<Net> net;
	std::vector<Inst> inst;
	std::vector<int> outs;
	std::unordered_map<std::string, int> id;
	std::map<std::string, std::pair<int, int>> range; // of each vector: [first:second]
	auto net_of = [&](const std::string &name) {
		auto [it, fresh] = id.try_emplace(name, net.size());
		if (fresh) net.push_back({name});
		return it->second;
	};
	const int zero = net_of("1'b0"), one = net_of("1'b1");
	net[zero].lit = 0, net[one].lit = 1;

	size_t p = 0;
	auto get = [&]() -> const std::string & {
		if (p == tok.size()) die("Verilog: the file ends inside a statement");
		return tok[p++];
	};
	// the token that get would return, or nothing at the end of the file
	auto peek = [&]() -> const std::string & {
		static const std::string none;
		return p < tok.size() ? tok[p] : none;
	};
	auto expect = [&](const char *t) {
		if (get() != t) die(std::string("Verilog: expected ") + t + " before " + (p < tok.size() ? tok[p] : "the end") + " (named connections only)");
	};
	auto bits_of = [&](const std::string &name, int from, int to) { // bits from..to of a vector, the last one least significant
		std::vector<int> b;
		for (int i = to;; i += from > to ? 1 : -1)
		{
			b.push_back(net_of(name + "[" + std::to_string(i) + "]"));
			if (i == from) return b;
		}
	};
	// the nets of an operand, least significant first
	std::function<std::vector<int>()> operand = [&]() {
		const std::string t = get();
		std::vector<int> b;
		if (t == "{") // a concatenation: its last part is the least significant
		{
			std::vector<std::vector<int>> parts;
			do parts.push_back(operand());
			while (get() == ",");
			for (size_t i = parts.size(); i-- > 0;) b.insert(b.end(), parts[i].begin(), parts[i].end());
		}
		else if (const size_t q = t.find('\''); q != std::string::npos) // a sized constant
		{
			size_t d = q + 1 + (std::tolower(t[q + 1]) == 's');
			const int base = std::tolower(t[d]) == 'b' ? 2 : std::tolower(t[d]) == 'h' ? 16 : std::tolower(t[d]) == 'o' ? 8 : 10;
			const std::string digits = t.substr(d + 1);
			if (digits.find_first_of("xXzZ?") != std::string::npos) die("Verilog: constant " + t + " has x or z digits");
			const uint64_t value = std::stoull(digits, nullptr, base);
			for (int i = 0; i < std::stoi(t.substr(0, q)); ++i) b.push_back(i < 64 && ((value >> i) & 1) ? one : zero);
		}
		else if (peek() == "[")
		{
			++p;
			const int from = std::stoi(get()), to = peek() == ":" ? (++p, std::stoi(get())) : from;
			expect("]");
			b = bits_of(t, from, to);
		}
		else if (auto r = range.find(t); r != range.end()) b = bits_of(t, r->second.first, r->second.second);
		else b.push_back(net_of(t));
		return b;
	};

	while (p < tok.size())
	{
		const std::string t = get();
		if (t == "endmodule") break;
		if (t == "module")
			while (get() != ";") {} // the port list: the declarations follow
		else if (t == "input" || t == "output" || t == "wire")
		{
			while (peek() == "wire" || peek() == "reg" || peek() == "signed") ++p;
			bool vec = peek() == "[";
			int from = 0, to = 0;
			if (vec) ++p, from = std::stoi(get()), expect(":"), to = std::stoi(get()), expect("]");
			for (std::string sep = ","; sep == ","; sep = get())
			{
				const std::string name = get();
				if (vec) range[name] = {from, to};
				for (int b : vec ? bits_of(name, from, to) : std::vector<int>{net_of(name)})
				{
					if (t == "input") net[b].lit = m.g.input();
					if (t == "input" && asm_out) m.call(net[b].lit, net[b].name); // an input keeps its own name
					if (t == "output") outs.push_back(b);
				}
			}
		}
		else if (t == "assign")
		{
			const auto l = operand();
			expect("=");
			const auto r = operand();
			expect(";");
			if (l.size() != r.size()) die("Verilog: assign between " + std::to_string(l.size()) + " and " + std::to_string(r.size()) + " bits");
			for (size_t i = 0; i < l.size(); ++i) net[l[i]].same = r[i];
		}
		else
		{
			auto c = lib.find(t);
			if (c == lib.end()) die("Verilog: " + t + " is not a gate of the library");
			const Cell &cell = c->second;
			Inst in{&cell, std::vector<int>(cell.pins.size(), -1), tline[p - 1], 0, ""};
			int out = -1;
			const std::string name = get();
			if (asm_out) in.name = t + " " + name;
			expect("(");
			while (peek() != ")")
			{
				expect(".");
				const std::string pin = get();
				expect("(");
				const auto b = operand();
				expect(")");
				if (b.size() != 1) die("Verilog: pin " + pin + " of " + name + " is not one bit");
				const size_t j = std::find(cell.pins.begin(), cell.pins.end(), pin) - cell.pins.begin();
				if (pin == cell.out) out = b[0];
				else if (j < cell.pins.size()) in.pin[j] = b[0];
				else die("Verilog: gate " + t + " has no pin " + pin);
				if (peek() == ",") ++p;
			}
			++p;
			expect(";");
			in.last = tline[p - 1];
			if (out < 0 || std::count(in.pin.begin(), in.pin.end(), -1)) die("Verilog: " + name + " leaves a pin of " + t + " open");
			net[out].inst = inst.size();
			inst.push_back(in);
		}
	}

	// each net's literal, from its driver's
	std::vector<char> busy(net.size(), 0);
	std::function<int(int)> lit = [&](int n) {
		if (net[n].lit >= 0) return net[n].lit;
		if (busy[n]) die("Verilog: " + net[n].name + " is in a combinational loop");
		busy[n] = 1;
		int l;
		if (net[n].same >= 0) l = lit(net[n].same);
		else if (net[n].inst >= 0)
		{
			const Inst &g = inst[net[n].inst];
			int in[6];
			for (size_t j = 0; j < g.pin.size(); ++j) in[j] = lit(g.pin[j]);
			if (asm_out) m.g.cur = m.src.size(), m.src.push_back({g.line, g.last, g.name});
			l = m.g.func(g.cell->tt, in, g.pin.size());
			if (asm_out && m.g.from[l >> 1] != m.g.cur) m.drives.emplace(l >> 1, m.g.cur);
		}
		else die("Verilog: nothing drives " + net[n].name);
		return net[n].lit = l;
	};
	for (int o : outs) m.e.push_back(lit(o));
	if (m.e.empty()) die("Verilog: the module has no outputs");
	if (asm_out) // a node is called by the first net of the file that it is: one that a gate drives, before one that is assigned
		for (int assigned = 0; assigned < 2; ++assigned)
			for (const Net &x : net)
				if (x.lit >= 0 && (x.same >= 0) == assigned) m.call(x.lit, x.name);
	m.n_inputs = m.g.ins.size();
	return m;
}

// The miter of the files named on the command line.
static Miter read(const std::vector<const char *> &files)
{
	try
	{
		Miter m = files.size() == 2 ? read_verilog(files[0], read_genlib(files[1])) : read_cnf(files[0]);
		m.file = files[0];
		m.file.erase(0, m.file.rfind('/') + 1);
		return m;
	}
	catch (const std::exception &e) // from the standard library, where it is given a number that is none
	{
		die(std::string("a number in ") + files[0] + " cannot be read (" + e.what() + ")");
	}
}

// An instruction on the values p, q and r. ANDN is ~p & q, ORN p | ~q, BCAX
// p ^ (q & ~r), MUX p ? q : r; TERN is any function, its truth table the
// instruction's immediate.
enum Kind : uint8_t { NONE, AND, OR, XOR, ANDN, ORN, XOR3, BCAX, MUX, TERN };

static uint8_t kind_tt(Kind k, uint8_t p, uint8_t q, uint8_t r)
{
	switch (k)
	{
	case AND: return p & q;
	case OR: return p | q;
	case XOR: return p ^ q;
	case ANDN: return ~p & q;
	case ORN: return p | ~q;
	case XOR3: return p ^ q ^ r;
	case BCAX: return p ^ (q & ~r);
	case MUX: return (p & q) | (~p & r);
	default: return 0;
	}
}

struct Target
{
	const char *name;
	int regs, words, cut; // registers; 64-bit words per register; inputs of the widest instruction
	std::vector<Kind> kinds;
};

static Target target()
{
#if defined(__x86_64__)
#ifndef NO_AVX512
	if (__builtin_cpu_supports("avx512f")) return {"AVX-512", 32, 8, 3, {TERN}};
#endif
	if (!__builtin_cpu_supports("avx2")) die("this CPU has no AVX2");
	return {"AVX2", 16, 4, 2, {AND, OR, XOR, ANDN}};
#elif defined(__aarch64__)
	bool sha3 = false;
#ifndef NO_SHA3
#ifdef __APPLE__
	int has = 0;
	size_t len = sizeof has;
	sha3 = !sysctlbyname("hw.optional.armv8_2_sha3", &has, &len, nullptr, 0) && has;
#else
	sha3 = getauxval(AT_HWCAP) & (1ul << 17); // HWCAP_SHA3
#endif
#endif
	// v8-v15 belong to the caller, which leaves 24 registers
	if (sha3) return {"NEON with SHA3", 24, 2, 3, {AND, OR, XOR, ANDN, ORN, MUX, XOR3, BCAX}};
	return {"NEON", 24, 2, 3, {AND, OR, XOR, ANDN, ORN, MUX}};
#else
#error "sim generates x86-64 or AArch64 code"
#endif
}

// one instruction: out = kind(in[0], in[1], in[2]) on values (TERN: the
// function tt of the k values, in[j] bit j of its row)
struct Op
{
	Kind kind;
	uint8_t tt;
	int k, out, in[3];
};

struct Output
{
	int val;  // the value, or -1 for a constant
	bool inv; // to be inverted (a constant: 1)
};

struct Mapped
{
	int n = 0;           // inputs read: values 0..n-1; instruction i computes value n + i
	std::vector<int> in; // which input of the circuit each of those is
	std::vector<Op> ops;
	std::vector<Output> outs;
	int ands = 0; // AND nodes the error bits depend on
	// for the listing: the name of each value, the gates of the file that each instruction stands for, what each output is
	std::vector<std::string> name, gates, out_is;
};

// Covers the graph with cuts of at most tg.cut leaves, each one instruction.
// From the inputs up, every node gets its cuts (leaf sets that fix its value,
// with its truth table on them), merged from its fanins' cuts, and picks the
// one of least area flow: 1 for its instruction plus the flow of the leaves,
// a node's flow shared between the nodes that read it. A node is held
// inverted when that makes its cut an instruction, and the leaves' own
// inversions are folded into the truth table first. Then, from the error bits
// down, only the nodes that a chosen cut reads are kept.
static Mapped map(const Miter &m, const Target &tg)
{
	const Aig &g = m.g;
	const int N = g.fan.size();
	auto is_and = [&](int v) { return g.fan[v][0] || g.fan[v][1]; };

	struct Insn
	{
		Kind kind = NONE;
		uint8_t role[3] = {0, 1, 2}; // the leaf in each of p, q, r
		bool neg = false;            // the instruction computes the complement
	};
	// the instruction for each truth table of 2 and of 3 leaves
	Insn table[4][256];
	for (int k = 2; k <= tg.cut; ++k)
	{
		const int mask = (1 << (1 << k)) - 1;
		for (Kind kind : tg.kinds)
		{
			if (kind == TERN)
			{
				for (int tt = 0; tt <= mask; ++tt) table[k][tt].kind = TERN;
				continue;
			}
			if ((kind >= XOR3 ? 3 : 2) != k) continue;
			// the values in every order
			static const uint8_t orders[2][6][3] = {{{0, 1, 2}, {1, 0, 2}}, {{0, 1, 2}, {0, 2, 1}, {1, 0, 2}, {1, 2, 0}, {2, 0, 1}, {2, 1, 0}}};
			for (int i = 0; i < (k == 3 ? 6 : 2); ++i)
			{
				const uint8_t *role = orders[k - 2][i];
				const int tt = kind_tt(kind, X[role[0]], X[role[1]], X[role[2]]) & mask;
				table[k][tt] = {kind, {role[0], role[1], role[2]}, false};
				if (table[k][~tt & mask].kind == NONE) table[k][~tt & mask] = {kind, {role[0], role[1], role[2]}, true};
			}
		}
	}

	// the nodes the error bits depend on, and how many times each is read
	std::vector<int> refs(N, 0);
	for (int l : m.e) ++refs[l >> 1];
	for (int v = N; v-- > 1;)
		if (refs[v] && is_and(v))
			for (int l : g.fan[v]) ++refs[l >> 1];

	struct Cut
	{
		int leaf[3], n;
		uint8_t tt;
		float flow;
	};
	// the truth table of cut a on the leaves of the larger cut c
	auto stretch = [](const Cut &a, const Cut &c) {
		int at[3] = {};
		for (int j = 0; j < a.n; ++j) at[j] = std::find(c.leaf, c.leaf + c.n, a.leaf[j]) - c.leaf;
		uint8_t tt = 0;
		for (int r = 0; r < (1 << c.n); ++r)
		{
			int q = 0;
			for (int j = 0; j < a.n; ++j) q |= ((r >> at[j]) & 1) << j;
			tt |= ((a.tt >> q) & 1) << r;
		}
		return tt;
	};
	std::vector<std::vector<Cut>> cuts(N);
	std::vector<Cut> best(N);
	std::vector<Insn> how(N);
	std::vector<float> flow(N, 0);
	Mapped r;
	for (int v = 1; v < N; ++v)
	{
		if (!refs[v] || !is_and(v)) continue;
		++r.ands;
		std::vector<Cut> side[2], cs;
		for (int i = 0; i < 2; ++i)
		{
			const int u = g.fan[v][i] >> 1;
			side[i] = cuts[u];
			side[i].push_back({{u, 0, 0}, 1, 0x2, flow[u]}); // the fanin itself
		}
		float least = 1e30f;
		for (const Cut &a : side[0])
			for (const Cut &b : side[1])
			{
				Cut c{};
				bool fits = true;
				for (int i = 0, j = 0; fits && (i < a.n || j < b.n);)
				{
					const int x = j == b.n || (i < a.n && a.leaf[i] <= b.leaf[j]) ? a.leaf[i] : b.leaf[j];
					i += i < a.n && a.leaf[i] == x, j += j < b.n && b.leaf[j] == x;
					if (c.n == tg.cut) fits = false;
					else c.leaf[c.n++] = x;
				}
				if (!fits || c.n < 2) continue;
				if (std::any_of(cs.begin(), cs.end(), [&](const Cut &o) { return o.n == c.n && std::equal(c.leaf, c.leaf + c.n, o.leaf); })) continue;
				const int mask = (1 << (1 << c.n)) - 1;
				c.tt = (stretch(a, c) ^ (g.fan[v][0] & 1 ? mask : 0)) & (stretch(b, c) ^ (g.fan[v][1] & 1 ? mask : 0));
				// a cut whose function ignores a leaf is not used
				bool all = true;
				uint8_t held = c.tt;
				for (int j = 0; j < c.n; ++j)
				{
					const uint8_t x = X[j] & mask, hi = (c.tt & x) >> (1 << j), lo = c.tt & ~x;
					all = all && hi != lo;
					if (how[c.leaf[j]].neg) held = ((held & x) >> (1 << j)) | ((held & ~x) << (1 << j));
					c.flow += flow[c.leaf[j]];
				}
				if (!all) continue;
				cs.push_back(c);
				const Insn &in = table[c.n][held & mask];
				if (in.kind != NONE && 1 + c.flow < least) least = 1 + c.flow, best[v] = c, best[v].tt = held & mask, how[v] = in;
			}
		flow[v] = least / refs[v];
		std::sort(cs.begin(), cs.end(), [](const Cut &a, const Cut &b) { return a.flow < b.flow; });
		if (cs.size() > 8) cs.resize(8);
		cuts[v].swap(cs);
	}

	std::vector<char> need(N, 0);
	for (int l : m.e) need[l >> 1] = 1;
	for (int v = N; v-- > 1;)
		if (need[v] && is_and(v))
			for (int j = 0; j < best[v].n; ++j) need[best[v].leaf[j]] = 1;
	std::vector<int> val(N, -1);
	for (size_t i = 0; i < g.ins.size(); ++i)
		if (need[g.ins[i]]) val[g.ins[i]] = r.n++, r.in.push_back(i);
	for (int v = 1; v < N; ++v)
		if (need[v] && is_and(v))
		{
			Op o{how[v].kind, best[v].tt, best[v].n, val[v] = r.n + (int)r.ops.size(), {}};
			for (int j = 0; j < o.k; ++j) o.in[j] = val[best[v].leaf[how[v].role[j]]];
			r.ops.push_back(o);
		}
	for (int l : m.e) r.outs.push_back({val[l >> 1], bool((l & 1) ^ how[l >> 1].neg)});

	// For the listing. A value is called by the signal it is; a result
	// in inverted form is the complement of its node. An instruction stands for
	// the gates whose nodes lie between its node and the leaves of its cut.
	if (asm_out)
	{
		r.name.resize(r.n);
		for (int v = 1; v < N; ++v)
		{
			if (val[v] < 0) continue;
			std::string s = (size_t)v < m.label.size() ? m.label[v] : "";
			if (s.empty()) s = val[v] < r.n ? "input" + std::to_string(r.in[val[v]]) : "v" + std::to_string(val[v] - r.n);
			else if (how[v].neg) s = flip(s);
			if (val[v] < r.n)
			{
				r.name[val[v]] = s;
				continue;
			}
			r.name.push_back(s);
			std::vector<int> cone{v}, ids;
			const int *leaf = best[v].leaf, *end = leaf + best[v].n;
			for (auto [it, last] = m.drives.equal_range(v); it != last; ++it) ids.push_back(it->second);
			for (size_t i = 0; i < cone.size(); ++i)
			{
				if (g.from[cone[i]] >= 0) ids.push_back(g.from[cone[i]]);
				for (int l : g.fan[cone[i]])
					if (is_and(l >> 1) && std::find(leaf, end, l >> 1) == end && std::find(cone.begin(), cone.end(), l >> 1) == cone.end())
						cone.push_back(l >> 1);
			}
			std::sort(ids.begin(), ids.end(), [&](int a, int b) { return m.src[a].line != m.src[b].line ? m.src[a].line < m.src[b].line : a < b; });
			ids.erase(std::unique(ids.begin(), ids.end()), ids.end());
			std::string from;
			for (int id : ids)
			{
				const Miter::Gate &s = m.src[id];
				from += (from.empty() ? "" : ", ") + m.file + ":" + std::to_string(s.line) + (s.last > s.line ? "-" + std::to_string(s.last) : "") + " " + s.what;
			}
			r.gates.push_back(from);
		}
	}
	return r;
}

// The instructions as machine code, in fragments: each is void code(uint64_t
// *V), V the values' memory, tg.words words a slot. A fragment reads what it
// does not compute from given slots and stores what others need to given
// slots (see generate). Inside it a value lives in a register from the
// instruction that makes it; when a register is needed and none is free, the
// value read furthest ahead goes to memory.
struct Jit
{
	enum : int { DEAD = -1, END = INT_MAX };
	struct Reg
	{
		int val = -1, next = DEAD; // the value held and the instruction that reads it next
		bool dirty = false;        // not in memory
	};
	const Target &tg;
	std::vector<uint8_t> code;
	Reg reg[32];
	std::vector<int> where, mem;        // of each value: its register and its slot, or -1
	std::vector<int> free_slots, dying; // spill slots free now, and those free once the instruction is out
	std::vector<int> home;              // of each value that is an output as it is held: that output, or -1
	const std::vector<int> *to = nullptr; // the slot of each output of the fragment being generated
	int fixed = 0, slots = 0, most = 0; // values below fixed (read from memory) keep their slots; most: slots in use, over the fragments
	uint32_t pinned = 0;                // registers the instruction being generated still reads
	size_t gates = 0, moves = 0;
	// for the listing: the fragment being generated; the lines before it; what
	// the gate being generated computes; what the next instruction is for
	const Mapped *cur = nullptr;
	std::string head, says, why;

	Jit(const Target &t) : tg(t) {}

	// A line of the listing: the instruction whose bytes are code[at ...], its
	// bytes (on AArch64 as one word), and what it is for.
	void listed(size_t at, const std::string &insn)
	{
		std::string bytes;
#if defined(__x86_64__)
		for (size_t i = at; i < code.size(); ++i) bytes += fmt(i > at ? " %02x" : "%02x", code[i]);
		const int wide_as = 27;
#else
		bytes = fmt("%02x%02x%02x%02x", code[at + 3], code[at + 2], code[at + 1], code[at]);
		const int wide_as = 9;
#endif
		if (why.empty()) fprintf(asm_out, "\t%-47s %s %s\n", insn.c_str(), remark, bytes.c_str());
		else fprintf(asm_out, "\t%-47s %s %-*s %s\n", insn.c_str(), remark, wide_as, bytes.c_str(), why.c_str());
		why.clear();
	}

#if defined(__x86_64__)
	// VEX.256.66.0F op: dst = src1 op src2, src2 register b or slot (b < 0)
	void vex(uint8_t op, int dst, int src1, int b, int slot)
	{
		const size_t at = code.size();
		const int r = dst >> 3, x = b >= 0 ? b >> 3 : 0;
		if (!x) code.insert(code.end(), {0xC5, uint8_t((!r) << 7 | (~src1 & 15) << 3 | 5)});
		else code.insert(code.end(), {0xC4, uint8_t((!r) << 7 | 1 << 6 | (!x) << 5 | 1), uint8_t((~src1 & 15) << 3 | 5)});
		code.push_back(op);
		modrm(dst, b, 32L * slot, 1);
		if (asm_out) text(at, op, dst, src1, b, 32L * slot, -1);
	}
	// EVEX.512.66.<map>.W1 op: dst, src1, src2 (register b or slot), then the immediate if any
	void evex(int map, uint8_t op, int dst, int src1, int b, int slot, int imm = -1)
	{
		const size_t at = code.size();
		const int rm = b >= 0 ? b : 0;
		code.insert(code.end(), {0x62, uint8_t((~dst >> 3 & 1) << 7 | (~rm >> 4 & 1) << 6 | (~rm >> 3 & 1) << 5 | (~dst >> 4 & 1) << 4 | map),
								 uint8_t(0x80 | (~src1 & 15) << 3 | 5), uint8_t(0x40 | (~src1 >> 4 & 1) << 3), op});
		modrm(dst, b, 64L * slot, 64);
		if (imm >= 0) code.push_back(imm);
		if (asm_out) text(at, op, dst, src1, b, 64L * slot, imm);
	}
	// The instruction as the GNU assembler reads it: the sources first, the
	// destination last. {disp8} keeps the one-byte offset 0 that modrm writes.
	void text(size_t at, uint8_t op, int dst, int src1, int b, long disp, int imm)
	{
		const char *const name = op == 0xDB ? "vpand" : op == 0xEB ? "vpor" : op == 0xEF ? "vpxor" : op == 0xDF ? "vpandn" : op == 0x76 ? "vpcmpeqd"
								 : op == 0x25 ? "vpternlogq" : wide() ? "vmovdqa64" : "vmovdqa";
		const char z = wide() ? 'z' : 'y';
		const std::string rm = b >= 0 ? fmt("%%%cmm%d", z, b) : fmt("%ld(%%rdi)", disp), d = fmt("%%%cmm%d", z, dst);
		std::string s = fmt("%s%-11s ", b < 0 && !disp ? "{disp8} " : "", name);
		if (op == 0x7F) s += d + ", " + rm;
		else if (op == 0x6F) s += rm + ", " + d;
		else s += (imm >= 0 ? fmt("$0x%02x, ", imm) : "") + rm + fmt(", %%%cmm%d, ", z, src1) + d;
		listed(at, s);
	}
	// register b, or [rdi + disp]; a one-byte displacement counts in units of scale
	void modrm(int dst, int b, long disp, int scale)
	{
		if (b >= 0) code.push_back(0xC0 | (dst & 7) << 3 | (b & 7));
		else if (disp / scale < 128) code.insert(code.end(), {uint8_t(0x47 | (dst & 7) << 3), uint8_t(disp / scale)});
		else
		{
			code.push_back(0x87 | (dst & 7) << 3);
			for (int k = 0; k < 4; ++k) code.push_back(disp >> (8 * k));
		}
	}
	bool wide() const { return tg.words == 8; }
	void move(uint8_t op, int r, int b, int slot) { ++moves, wide() ? evex(1, op, r, 0, b, slot) : vex(op, r, 0, b, slot); }
	void load(int r, int slot) { move(0x6F, r, -1, slot); } // vmovdqa
	void store(int r, int slot) { move(0x7F, r, -1, slot); }
	void copy(int d, int s) { move(0x6F, d, s, 0); }
	void all_ones(int r) { wide() ? evex(3, 0x25, r, r, r, 0, 0xFF) : vex(0x76, r, r, r, 0); } // vpternlogq; vpcmpeqd
	// d = ~s; AVX2 has no not, so it needs a register of ones
	void invert(int d, int s, int ones) { wide() ? evex(3, 0x25, d, s, s, 0, 0x55) : vex(0xEF, d, s, ones, 0); }
	void finish() // vzeroupper; ret
	{
		code.insert(code.end(), {0xC5, 0xF8, 0x77});
		if (asm_out) listed(code.size() - 3, "vzeroupper");
		code.push_back(0xC3);
		if (asm_out) listed(code.size() - 1, "ret");
	}

	void gate(const Op &o, const int *next, int out_next)
	{
		int v[3] = {o.in[0], o.in[1], o.in[2]}, r[3], s[3];
		bool died[3] = {};
		for (int j = 0; j < o.k; ++j) died[j] = next[j] == DEAD;
		if (!wide())
		{
			// dst = p op q: p in a register, q there or in memory
			static const uint8_t opcode[] = {0, 0xDB, 0xEB, 0xEF, 0xDF}; // vpand, vpor, vpxor, vpandn
			if (o.kind != ANDN && where[v[0]] < 0 && where[v[1]] >= 0) std::swap(v[0], v[1]);
			const int p = ensure(v[0]), q = where[v[1]], qs = mem[v[1]];
			reads(o, next);
			const int d = take();
			why = says;
			vex(opcode[o.kind], d, p, q, qs);
			return made(d, o.out, out_next);
		}
		// vpternlogq a, b, c, imm: a = imm[4a + 2b + c] bit by bit, a and b
		// registers, c a register or memory. Two values: b and c, and a
		// table that ignores a. Three: a is one that is read here for the
		// last time, else a copy.
		int a = -1, b, c = -1, d;
		for (int j = 0; j < o.k; ++j)
			if (where[v[j]] < 0 && c < 0) c = j; // one value may stay in memory
		for (int j = 0; j < o.k; ++j)
			if (j != c) ensure(v[j]);
		for (int j = 0; j < o.k; ++j) r[j] = where[v[j]], s[j] = mem[v[j]];
		reads(o, next);
		if (o.k == 2) c = c < 0 ? 0 : c, b = 1 - c, d = take();
		else
		{
			for (int j = 0; j < 3; ++j)
				if (j != c && died[j]) a = j;
			if (a >= 0) d = r[a];
			else
			{
				a = c == 0;
				pin(r[0]), pin(r[1]), pin(r[2]);
				d = take();
				if (asm_out) why = "a copy of " + cur->name[v[a]] + ", which the next instruction overwrites";
				copy(d, r[a]);
			}
			if (c < 0) c = a == 0;
			b = 3 - a - c;
		}
		int imm = 0;
		for (int i = 0; i < 8; ++i)
			imm |= ((o.tt >> (((i & 1) << c) | ((i >> 1 & 1) << b) | (o.k == 3 ? (i >> 2) << a : 0))) & 1) << i;
		why = says;
		evex(3, 0x25, d, r[b], r[c], s[c], imm);
		made(d, o.out, out_next);
	}
#else
	int phys(int r) const { return r < 8 ? r : r + 8; } // v0-v7 and v16-v31
	void word(uint32_t w)
	{
		for (int k = 0; k < 4; ++k) code.push_back(w >> (8 * k));
	}
	std::string V(int r) const { return fmt("v%d.16b", phys(r)); }
	void op3(uint32_t base, int d, int n, int m, int a = 0)
	{
		word(base | phys(m) << 16 | phys(a) << 10 | phys(n) << 5 | phys(d));
		if (!asm_out) return;
		const char *const name = base == 0x4E201C00 ? "and" : base == 0x4EA01C00 ? "orr" : base == 0x6E201C00 ? "eor" : base == 0x4E601C00 ? "bic"
								 : base == 0x4EE01C00 ? "orn" : base == 0xCE000000 ? "eor3" : base == 0xCE200000 ? "bcax" : base == 0x6E601C00 ? "bsl"
								 : base == 0x6EA01C00 ? "bit" : "bif";
		listed(code.size() - 4, fmt("%-5s ", name) + V(d) + ", " + V(n) + ", " + V(m) + (base >> 24 == 0xCE ? ", " + V(a) : ""));
	}
	// ldr or str q, [x0, #16 * slot]; past 4095 slots through x1
	void slot_op(uint32_t base, int r, int slot)
	{
		++moves;
		if (slot >= 4096)
		{
			word(0x91400001 | (slot >> 8) << 10); // add x1, x0, #(slot / 256), lsl #12
			if (asm_out)
			{
				const std::string keep = why;
				why = "x1: the address of slot " + std::to_string(slot & ~255);
				listed(code.size() - 4, fmt("add   x1, x0, #%d, lsl #12", slot >> 8));
				why = keep;
			}
		}
		word(base | (slot >= 4096 ? slot & 255 : slot) << 10 | (slot >= 4096) << 5 | phys(r));
		if (asm_out)
			listed(code.size() - 4, fmt("%-5s q%d, [x%d, #%d]", base == 0x3DC00000 ? "ldr" : "str", phys(r), slot >= 4096, 16 * (slot >= 4096 ? slot & 255 : slot)));
	}
	void load(int r, int slot) { slot_op(0x3DC00000, r, slot); }
	void store(int r, int slot) { slot_op(0x3D800000, r, slot); }
	void copy(int d, int s) { ++moves, op3(0x4EA01C00, d, s, s); } // orr
	void invert(int d, int s, int)                                // not
	{
		word(0x6E205800 | phys(s) << 5 | phys(d));
		if (asm_out) listed(code.size() - 4, "not   " + V(d) + ", " + V(s));
	}
	void all_ones(int r) // eor, not: the note of the listing belongs to the second
	{
		std::string then;
		std::swap(then, why);
		if (asm_out) why = "0";
		op3(0x6E201C00, r, r, r);
		why = then;
		invert(r, r, 0);
	}
	void finish()                                                      // ret
	{
		word(0xD65F03C0);
		if (asm_out) listed(code.size() - 4, "ret");
	}

	void gate(const Op &o, const int *next, int out_next)
	{
		int r[3] = {};
		bool died[3];
		for (int j = 0; j < o.k; ++j) r[j] = ensure(o.in[j]), died[j] = next[j] == DEAD;
		reads(o, next);
		int d;
		if (o.kind != MUX) d = take();
		why = says;
		switch (o.kind)
		{
		case AND: op3(0x4E201C00, d, r[0], r[1]); break;
		case OR: op3(0x4EA01C00, d, r[0], r[1]); break;        // orr
		case XOR: op3(0x6E201C00, d, r[0], r[1]); break;       // eor
		case ANDN: op3(0x4E601C00, d, r[1], r[0]); break;      // bic: q & ~p
		case ORN: op3(0x4EE01C00, d, r[0], r[1]); break;       // orn: p | ~q
		case XOR3: op3(0xCE000000, d, r[0], r[1], r[2]); break; // eor3
		case BCAX: op3(0xCE200000, d, r[0], r[1], r[2]); break; // bcax: p ^ (q & ~r)
		default:
			// p ? q : r overwrites one of the three: bsl the selector, bit
			// the value taken when it is 0, bif the one taken when it is 1
			if (died[0]) op3(0x6E601C00, d = r[0], r[1], r[2]);
			else if (died[2]) op3(0x6EA01C00, d = r[2], r[1], r[0]);
			else if (died[1]) op3(0x6EE01C00, d = r[1], r[2], r[0]);
			else
			{
				pin(r[0]), pin(r[1]), pin(r[2]);
				d = take();
				if (asm_out) why = "a copy of " + cur->name[o.in[0]] + ", which the next instruction overwrites";
				copy(d, r[0]);
				why = says;
				op3(0x6E601C00, d, r[1], r[2]);
			}
		}
		made(d, o.out, out_next);
	}
#endif

	void pin(int r)
	{
		if (r >= 0) pinned |= 1u << r;
	}
	// a register: a free one, else the one whose value is read furthest
	// ahead (one that is in memory already, between equals), stored first.
	// An output is stored to its own slot, where it has to go in any case;
	// any other value to a spill slot.
	int take()
	{
		int b = -1;
		for (int r = 0; r < tg.regs; ++r)
		{
			if (pinned >> r & 1) continue;
			if (reg[r].val < 0) return r;
			if (b < 0 || reg[r].next > reg[b].next || (reg[r].next == reg[b].next && reg[b].dirty && !reg[r].dirty)) b = r;
		}
		const int v = reg[b].val;
		if (reg[b].dirty)
		{
			const int k = home[v];
			if (k >= 0) mem[v] = (*to)[k];
			else if (free_slots.empty()) mem[v] = slots++;
			else mem[v] = free_slots.back(), free_slots.pop_back();
			if (asm_out)
				why = k >= 0 ? "store " + cur->name[v] + " in slot " + std::to_string(mem[v]) + ": " + cur->out_is[k] + ", now that its register is needed"
							 : "keep " + cur->name[v] + " in slot " + std::to_string(mem[v]) + ": its register is needed";
			store(b, mem[v]);
		}
		where[v] = -1;
		reg[b] = Reg();
		return b;
	}
	// the register of a value, loaded if it is in memory
	int ensure(int v)
	{
		if (where[v] < 0)
		{
			const int r = take();
			if (asm_out) why = "load " + cur->name[v] + " (slot " + std::to_string(mem[v]) + ")";
			load(r, mem[v]);
			reg[r] = {v, DEAD, false};
			where[v] = r;
		}
		pin(where[v]);
		return where[v];
	}
	// the instruction's reads are placed: a value read for the last time
	// gives up its register and its slot, which the output may take
	void reads(const Op &o, const int *next)
	{
		for (int j = 0; j < o.k; ++j)
		{
			const int v = o.in[j];
			if (next[j] != DEAD)
			{
				if (where[v] >= 0) reg[where[v]].next = next[j];
				continue;
			}
			if (where[v] >= 0) reg[where[v]] = Reg(), where[v] = -1;
			if (v >= fixed && mem[v] >= 0) dying.push_back(mem[v]), mem[v] = -1;
		}
		pinned = 0;
	}
	void made(int d, int out, int next)
	{
		++gates;
		reg[d] = {out, next, true};
		where[out] = d;
		free_slots.insert(free_slots.end(), dying.begin(), dying.end());
		dying.clear();
		pinned = 0;
	}

	// One fragment of the code, void code(uint64_t *V): the instructions of m,
	// its values below m.n read from the slots in_slot, its outputs stored to
	// the slots out_slot. What it spills goes to the slots from spill on:
	// every fragment may use those, as nothing stays there between two calls.
	// An output that loses its register goes to its own slot instead.
	// Returns where the fragment starts.
	size_t generate(const Mapped &m, const std::vector<int> &in_slot, const std::vector<int> &out_slot, int spill)
	{
#if defined(__x86_64__)
		const size_t gap = code.size();
		while (code.size() % 16) code.push_back(0xCC);
		if (asm_out && code.size() > gap) why = "the next group starts at a multiple of 16", listed(gap, ".p2align 4, 0xcc");
#endif
		if (asm_out) fputs(head.c_str(), asm_out);
		cur = &m;
		const size_t start = code.size();
		const int values = m.n + m.ops.size();
		for (Reg &x : reg) x = Reg();
		free_slots.clear(), dying.clear(), pinned = 0;
		// the next read of each instruction's output and of each value it reads
		std::vector<int> nxt(values, DEAD), out_next(m.ops.size());
		std::vector<std::array<int, 3>> in_next(m.ops.size());
		for (auto &o : m.outs)
			if (o.val >= 0) nxt[o.val] = END;
		for (size_t i = m.ops.size(); i-- > 0;)
		{
			out_next[i] = nxt[m.ops[i].out];
			for (int j = 0; j < m.ops[i].k; ++j) in_next[i][j] = nxt[m.ops[i].in[j]], nxt[m.ops[i].in[j]] = i;
		}
		where.assign(values, -1);
		mem.assign(values, -1);
		for (int v = 0; v < m.n; ++v) mem[v] = in_slot[v];
		// a value that is an output as it is held: the first such output
		home.assign(values, -1), to = &out_slot;
		for (size_t k = m.outs.size(); k-- > 0;)
			if (m.outs[k].val >= m.n && !m.outs[k].inv) home[m.outs[k].val] = (int)k;
		fixed = m.n, slots = spill;
		for (size_t i = 0; i < m.ops.size(); ++i)
		{
			const Op &o = m.ops[i];
			for (int j = 0; j < o.k; ++j) pin(where[o.in[j]]);
			if (asm_out)
			{
				const std::string nm[3] = {m.name[o.in[0]], o.k > 1 ? m.name[o.in[1]] : "", o.k > 2 ? m.name[o.in[2]] : ""};
				says = m.name[o.out] + " = " + formula(o.kind == TERN ? o.tt : kind_tt(o.kind, X[0], X[1], X[2]), o.k, nm);
				says.resize(std::max<size_t>(says.size(), 31), ' ');
				says += " " + m.gates[i];
			}
			gate(o, in_next[i].data(), out_next[i]);
		}
		// the outputs, put right where they are in inverted form. Slots of
		// constant 0 are never written: the memory starts as zeros.
		const int t = take();
		pin(t);
		int ones = -1;
		if (tg.words == 4 && std::any_of(m.outs.begin(), m.outs.end(), [](const Output &o) { return o.val >= 0 && o.inv; }))
		{
			ones = take(), pin(ones);
			if (asm_out) why = "all ones: the xor with it inverts";
			all_ones(ones);
		}
		for (size_t k = 0; k < m.outs.size(); ++k)
		{
			const Output &o = m.outs[k];
			int r = t;
			if (o.val < 0 && !o.inv) continue;
			if (o.val >= 0 && !o.inv && mem[o.val] == out_slot[k]) continue; // stored when its register was needed
			const std::string nm = !asm_out ? "" : o.val < 0 ? "1" : m.name[o.val];
			if (asm_out) why = o.val < 0 ? "1" : "load " + nm + " (slot " + std::to_string(mem[o.val]) + ")";
			if (o.val < 0) all_ones(t);
			else if (where[o.val] >= 0) r = where[o.val];
			else load(t, mem[o.val]);
			if (asm_out) why = flip(nm) + ": " + nm + " inverted";
			if (o.val >= 0 && o.inv) invert(t, r, ones), r = t;
			if (asm_out) why = "store " + (o.val >= 0 && o.inv ? flip(nm) : nm) + " in slot " + std::to_string(out_slot[k]) + ": " + m.out_is[k];
			store(r, out_slot[k]);
		}
		finish();
		most = std::max(most, slots);
		return start;
	}

	// the fragments made executable: each is called at its start
	typedef void (*Code)(uint64_t *);
	uint8_t *seal()
	{
		void *p;
#if defined(__APPLE__) && defined(__aarch64__)
		// Apple silicon: one mapping, writable or executable per thread
		p = mmap(nullptr, code.size(), PROT_READ | PROT_WRITE | PROT_EXEC, MAP_PRIVATE | MAP_ANONYMOUS | MAP_JIT, -1, 0);
		if (p == MAP_FAILED) die("no executable memory");
		pthread_jit_write_protect_np(0);
		std::memcpy(p, code.data(), code.size());
		pthread_jit_write_protect_np(1);
		sys_icache_invalidate(p, code.size());
#else
		p = mmap(nullptr, code.size(), PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
		if (p == MAP_FAILED) die("no executable memory");
		std::memcpy(p, code.data(), code.size());
		if (mprotect(p, code.size(), PROT_READ | PROT_EXEC)) die("no executable memory");
		__builtin___clear_cache((char *)p, (char *)p + code.size());
#endif
		return (uint8_t *)p;
	}
};

// an unsigned integer of any size: the sums of |e| and e^2 pass 128 bits on wide outputs
#if defined(__x86_64__)
#ifndef PAIR_COST_256
#define PAIR_COST_256 12
#endif
#ifndef PAIR_COST_512
#define PAIR_COST_512 8
#endif
// The metrics of a block on 256-bit registers, for a register of four words on a
// processor with AVX2 and GFNI. The sum of e^2 from the ones of every pair
// a[i] & a[j] costs K (K + 1) / 2 counts a block. Here the K slices of |e|
// become digits of seven bits, one byte for each assignment: seven slices are
// interleaved byte by byte, so that a 64-bit word holds eight assignments of
// each of them, and vgf2p8affineqb transposes this 8 x 8 matrix of bits. The sum
// of |e| is then the sum of the digits (vpsadbw) and the sum of e^2 is made of
// the sums of the products of two digits (vpmaddubsw, which takes one factor as
// signed: hence seven bits and not eight). All sums are integers and exact.
//
// Two things make a block cheaper. An error bit that is the constant 0 has a
// slice of e that is 0 everywhere, and in a block without a negative error
// |e| is e, so only the other slices are read there. And where few slices of
// |e| are set on a block, the ones of their pairs are fewer instructions than
// the digits after all: each block takes the cheaper of the two by the costs
// below, and the totals of both add up at the end. A block that has every
// slice read and takes the digits keeps the loops over all K slices.
struct DigitSums
{
	const int K, ND, NP;			 // slices of |e|, digits, pairs of digits d <= f
	uint64_t *mem;					 // registers: a[K], D[8 ND], s32[NP], d64[ND]
	std::vector<uint64_t> sum, prod; // the totals of a digit and of a pair, after finish()
	uint32_t pending = 0;			 // blocks in s32 since the last flush
	std::vector<char> live;			 // the digits to sum on a block: those not 0 on every assignment, or none
	// what a digit, a product of two digits and a pair of slices cost a block, in instructions
	enum { DIGIT_COST = 40, PRODUCT_COST = 24, PAIR_COST = PAIR_COST_256 };
	// A block with no negative error has |e| = e, and a slice of e that is the constant 0 is then not read.
	// Where few slices are set on a block, the sums come from the ones of the slices and of their pairs,
	// as without digits: slice i alone gives the sum of |e| and 2^(2i) of the sum of e^2, and a pair
	// i < j gives 2^(i + j + 1), so the pairs of one i + j share a total.
	std::vector<int> nz, zs, at, lv;   // the slices that are not the constant 0 and those that are; where
									   // the slices of each digit begin in nz; the slices set on a block
	std::vector<int> most;			   // by the digits alive: up to this many pairs are counted in their place
	std::vector<uint64_t> alone, both; // the ones of slice i, and of the pairs i < j by i + j
	bool pairs, dirty = false;		   // pairs are counted at all; a[k] of a slice k in zs may not be 0
	int miss = 0, rest = 0;			   // after a block that took the digits, the slices are not looked at for a while
	std::vector<int> all;			   // every slice
	std::vector<const uint64_t *> slot; // where the slices in nz are, from the first block on
	bool wz = false;				   // the largest |e| so far has a bit at a slice in zs

	// mode: 0 never counts pairs, 2 always does, any other value takes the cheaper by the costs; can: the processor can count them
	void slices(const std::vector<char> &zero, int mode, bool can)
	{
		for (int k = 0; k < K; ++k) (zero[k] ? zs : nz).push_back(k), all.push_back(k);
		at.assign(ND + 1, 0);
		for (int k : nz) ++at[k / 7 + 1];
		for (int d = 0; d < ND; ++d) at[d + 1] += at[d];
		lv.assign(K, 0), alone.assign(K, 0), both.assign(2 * K, 0);
		pairs = can && mode != 0;
		for (int d = 0; d <= ND; ++d) most.push_back(mode == 2 ? INT_MAX : (d * DIGIT_COST + d * (d + 1) / 2 * PRODUCT_COST) / PAIR_COST);
	}
	// whether w has a bit from lo up to hi - 1
	static bool bits(const std::vector<uint64_t> &w, int lo, int hi)
	{
		while (lo < hi)
		{
			const int end = std::min(hi, (lo | 63) + 1); // within one word
			uint64_t m = ~0ull << (lo & 63);
			if (end & 63) m &= ~(~0ull << (end & 63));
			if (w[lo >> 6] & m) return true;
			lo = end;
		}
		return false;
	}
	// the totals of the pairs into ones[i * K + j], i <= j: those of one i + j go to one pair of that sum
	void pairs_into(std::vector<uint64_t> &ones) const
	{
		for (int i = 0; i < K; ++i) ones[(size_t)i * K + i] += alone[i];
		for (int s = 1; s <= 2 * K - 3; ++s)
		{
			const int i = std::max(0, s - (K - 1));
			ones[(size_t)i * K + s - i] += both[s];
		}
	}

	DigitSums(int k, const std::vector<char> &zero, int mode) : K(k), ND((k + 6) / 7), NP(ND * (ND + 1) / 2), sum(ND, 0), prod(NP, 0), live(ND, 0)
	{
		const size_t bytes = (size_t)(K + 9 * ND + NP) * 32;
		mem = (uint64_t *)std::aligned_alloc(32, bytes);
		std::memset(mem, 0, bytes);
		slices(zero, mode, true);
	}
	~DigitSums() { std::free(mem); }
	DigitSums(const DigitSums &) = delete;

	__attribute__((target("avx2,popcnt"))) static uint64_t ones(__m256i x)
	{
		return _mm_popcnt_u64(_mm256_extract_epi64(x, 0)) + _mm_popcnt_u64(_mm256_extract_epi64(x, 1)) +
			   _mm_popcnt_u64(_mm256_extract_epi64(x, 2)) + _mm_popcnt_u64(_mm256_extract_epi64(x, 3));
	}
	// the sum of the four 64-bit parts of a register, taken from the register itself and not through memory
	__attribute__((target("avx2"))) static uint64_t sum64(__m256i x)
	{
		const __m128i s = _mm_add_epi64(_mm256_castsi256_si128(x), _mm256_extracti128_si256(x, 1));
		return (uint64_t)_mm_cvtsi128_si64(s) + (uint64_t)_mm_extract_epi64(s, 1);
	}
	// a 32-bit part of s32 grows by at most 8 * 4 * 127^2 a block: 4096 blocks fit
	__attribute__((target("avx2"))) void flush()
	{
		__m256i *s32 = (__m256i *)mem + K + 8 * ND;
		for (int p = 0; p < NP; ++p)
		{
			const __m256i x = s32[p]; // its eight 32-bit parts, widened to 64 bits and added
			prod[p] += sum64(_mm256_add_epi64(_mm256_cvtepu32_epi64(_mm256_castsi256_si128(x)), _mm256_cvtepu32_epi64(_mm256_extracti128_si256(x, 1))));
			s32[p] = _mm256_setzero_si256();
		}
		pending = 0;
	}
	__attribute__((target("avx2"))) void finish()
	{
		flush();
		const __m256i *d64 = (const __m256i *)mem + K + 8 * ND + NP;
		for (int d = 0; d < ND; ++d) sum[d] = sum64(d64[d]);
	}
	// the digits alive on the block, their sums and the sums of their products
	__attribute__((target("avx2,gfni"))) __attribute__((always_inline)) inline void digits()
	{
		__m256i *a = (__m256i *)mem, *D = a + K, *s32 = D + 8 * ND, *d64 = s32 + NP;
		const __m256i zero = _mm256_setzero_si256();
		// the digits. The transpose puts the slice of byte j of a word at bit 7 - j, so byte 0 is the
		// empty eighth slice and byte j is slice 7d + 7 - j. Byte p of the result is assignment p of the eight.
		const __m256i ident = _mm256_set1_epi64x((long long)0x8040201008040201ull), one16 = _mm256_set1_epi16(1);
		for (int d = 0; d < ND; ++d)
		{
			if (!live[d]) continue;
			__m256i r[8], u[8], v[8];
			r[0] = zero;
			for (int j = 1; j < 8; ++j) r[j] = 7 * d + 7 - j < K ? a[7 * d + 7 - j] : zero;
			for (int j = 0; j < 4; ++j) u[2 * j] = _mm256_unpacklo_epi8(r[2 * j], r[2 * j + 1]), u[2 * j + 1] = _mm256_unpackhi_epi8(r[2 * j], r[2 * j + 1]);
			for (int j = 0; j < 2; ++j)
			{
				v[4 * j] = _mm256_unpacklo_epi16(u[4 * j], u[4 * j + 2]), v[4 * j + 1] = _mm256_unpackhi_epi16(u[4 * j], u[4 * j + 2]);
				v[4 * j + 2] = _mm256_unpacklo_epi16(u[4 * j + 1], u[4 * j + 3]), v[4 * j + 3] = _mm256_unpackhi_epi16(u[4 * j + 1], u[4 * j + 3]);
			}
			for (int j = 0; j < 4; ++j)
			{
				D[d * 8 + 2 * j] = _mm256_gf2p8affine_epi64_epi8(ident, _mm256_unpacklo_epi32(v[j], v[j + 4]), 0);
				D[d * 8 + 2 * j + 1] = _mm256_gf2p8affine_epi64_epi8(ident, _mm256_unpackhi_epi32(v[j], v[j + 4]), 0);
			}
		}
		int p = 0;
		for (int d = 0; d < ND; ++d)
		{
			if (!live[d])
			{
				p += ND - d;
				continue;
			}
			__m256i sd = d64[d];
			for (int c = 0; c < 8; ++c) sd = _mm256_add_epi64(sd, _mm256_sad_epu8(D[d * 8 + c], zero));
			d64[d] = sd;
			for (int f = d; f < ND; ++f, ++p)
			{
				if (!live[f]) continue;
				__m256i sp = s32[p];
				for (int c = 0; c < 8; ++c) sp = _mm256_add_epi32(sp, _mm256_madd_epi16(_mm256_maddubs_epi16(D[d * 8 + c], D[f * 8 + c]), one16));
				s32[p] = sp;
			}
		}
		if (++pending == 4096) flush();
	}
	// one block: E[k] is slice k of e (two's complement, the sign at K - 1), valid the assignments that count
	__attribute__((target("avx2,gfni,popcnt")))
	void block(const uint64_t *const *E, const uint64_t *valid, uint64_t &nonzero, std::vector<uint64_t> &wce, uint64_t &wce_count,
			   std::vector<uint64_t> &big)
	{
		__m256i *const a = (__m256i *)mem;
		const __m256i zero = _mm256_setzero_si256(), val = _mm256_loadu_si256((const __m256i *)valid);
		const int K = this->K, ND = this->ND, nn = (int)nz.size();
		const bool dense = nn == K; // no slice is the constant 0: every block has every slice read
		const int *const nzp = nz.data(), *const atp = at.data();
		int *const l = lv.data();
		char *const alive = live.data();
		__m256i any = zero;
		if (slot.empty())
			for (int q = 0; q < nn; ++q) slot.push_back(E[nzp[q]]); // the same on every block
		const uint64_t *const *const En = slot.data();
		for (int q = 0; q < nn; ++q) any = _mm256_or_si256(any, _mm256_loadu_si256((const __m256i *)En[q]));
		any = _mm256_and_si256(any, val);
		if (_mm256_testz_si256(any, any)) return;
		nonzero += ones(any);
		// The slices of |e|. With look, those that are set on the block are listed in l: where they
		// are few, the ones of their pairs are fewer instructions than the digits.
		const __m256i sg = _mm256_loadu_si256((const __m256i *)E[K - 1]);
		const bool neg = !_mm256_testz_si256(sg, val), look = pairs && !rest;
		int nl = 0;
		if (neg)
		{
			// |e| = (e ^ s) + s: x = e ^ s is 0 at the sign's position, whose bit of |e| is the carry
			__m256i carry = _mm256_and_si256(sg, val);
			if (look)
				for (int k = 0; k < K; ++k)
				{
					const __m256i x = _mm256_and_si256(_mm256_xor_si256(_mm256_loadu_si256((const __m256i *)E[k]), sg), val);
					const __m256i t = _mm256_xor_si256(x, carry);
					a[k] = t;
					carry = _mm256_and_si256(carry, x);
					l[nl] = k, nl += !_mm256_testz_si256(t, t);
				}
			else
				for (int k = 0; k < K; ++k)
				{
					const __m256i x = _mm256_and_si256(_mm256_xor_si256(_mm256_loadu_si256((const __m256i *)E[k]), sg), val);
					a[k] = _mm256_xor_si256(x, carry);
					carry = _mm256_and_si256(carry, x);
				}
			dirty = true;
		}
		else
		{
			// no negative error: |e| = e, and its slices that are the constant 0 stay at 0 and are not read
			if (dirty)
			{
				for (int k : zs) a[k] = zero;
				dirty = false;
			}
			if (look)
				for (int q = 0; q < nn; ++q)
				{
					const __m256i t = _mm256_and_si256(_mm256_loadu_si256((const __m256i *)En[q]), val);
					a[nzp[q]] = t;
					l[nl] = nzp[q], nl += !_mm256_testz_si256(t, t);
				}
			else if (dense)
				for (int k = 0; k < K; ++k) a[k] = _mm256_and_si256(_mm256_loadu_si256((const __m256i *)E[k]), val);
			else
				for (int q = 0; q < nn; ++q) a[nzp[q]] = _mm256_and_si256(_mm256_loadu_si256((const __m256i *)En[q]), val);
		}
		bool counted = false;
		if (look)
		{
			// The digits alive, from the list, which is in rising order. A memset of alive here would be
			// a masked store, and the reads of alive after it would wait for it on every block.
			int digits_alive = 0;
			for (int i = 0, last = -1; i < nl; ++i)
			{
				const int d = l[i] / 7;
				digits_alive += d != last, last = d;
			}
			if (nl * (nl + 1) / 2 > most[digits_alive])
			{
				rest = miss = std::min(2 * miss + 1, 63);
				for (int d = 0, i = 0; d < ND; ++d)
				{
					const int from = i;
					while (i < nl && l[i] < 7 * d + 7) ++i;
					alive[d] = i > from;
				}
			}
			else
			{
				miss = 0, counted = true;
				uint64_t *const al = alone.data(), *const bo = both.data();
				for (int i = 0; i < nl; ++i)
				{
					const uint64_t *x = mem + 4 * l[i];
					al[l[i]] += _mm_popcnt_u64(x[0]) + _mm_popcnt_u64(x[1]) + _mm_popcnt_u64(x[2]) + _mm_popcnt_u64(x[3]);
					for (int j = i + 1; j < nl; ++j)
					{
						const uint64_t *y = mem + 4 * l[j];
						bo[l[i] + l[j]] += _mm_popcnt_u64(x[0] & y[0]) + _mm_popcnt_u64(x[1] & y[1]) + _mm_popcnt_u64(x[2] & y[2]) + _mm_popcnt_u64(x[3] & y[3]);
					}
				}
			}
		}
		else
		{
			// the digits that are not 0 on every assignment of the block: only they are transposed and summed
			if (rest) --rest;
			if (neg || dense)
				for (int d = 0; d < ND; ++d)
				{
					__m256i t = a[7 * d];
					for (int k = 7 * d + 1; k < 7 * d + 7 && k < K; ++k) t = _mm256_or_si256(t, a[k]);
					alive[d] = !_mm256_testz_si256(t, t);
				}
			else
				for (int d = 0; d < ND; ++d)
				{
					__m256i t = zero;
					for (int q = atp[d]; q < atp[d + 1]; ++q) t = _mm256_or_si256(t, a[nzp[q]]);
					alive[d] = !_mm256_testz_si256(t, t);
				}
		}
		if (!counted) digits();
		// The largest |e|. Few blocks reach the largest so far, so the block is first compared with
		// it from the top bit down: eq are the assignments that equal it down to bit k. An assignment
		// with a 1 where it has a 0 is above it, and with none left to equal it the block is done.
		// Only the slices c that may be set are looked at. Where the largest so far has a bit at a
		// slice between two of them, no assignment of the block equals it from there on.
		const int *const c = look ? l : neg ? all.data() : nzp;
		const int n = look ? nl : neg ? K : nn;
		const bool gaps = look || (!neg && wz);
		bool above = false;
		__m256i eq = val;
		int hi = K; // the slices from hi up are done
		if (!look && (neg || dense)) // every slice was read and none is left out: no list and no gap
			for (int k = K; k-- > 0;)
			{
				const bool some = !_mm256_testz_si256(eq, a[k]);
				if ((wce[k >> 6] >> (k & 63)) & 1)
				{
					eq = _mm256_and_si256(eq, a[k]);
					if (!some) break;
				}
				else if (some)
				{
					above = true;
					break;
				}
			}
		else
			for (int q = n; q-- > 0;)
			{
				const int k = c[q];
				if (gaps && bits(wce, k + 1, hi)) break;
				hi = k;
				const __m256i hit = _mm256_and_si256(eq, a[k]);
				const bool some = !_mm256_testz_si256(hit, hit);
				if ((wce[k >> 6] >> (k & 63)) & 1)
				{
					eq = hit;
					if (!some) break;
				}
				else if (some)
				{
					above = true;
					break;
				}
			}
		if (!above)
		{
			if (gaps && bits(wce, 0, hi)) return; // a bit of the largest so far at a slice that is 0 on the block
			if (!_mm256_testz_si256(eq, eq)) wce_count += ones(eq);
			return;
		}
		// a new largest |e|: its bits from the top down, and the assignments that have it
		__m256i top = any;
		std::fill(big.begin(), big.end(), 0);
		for (int q = n; q-- > 0;)
		{
			const int k = c[q];
			const __m256i t = _mm256_and_si256(top, a[k]);
			if (!_mm256_testz_si256(t, t)) top = t, big[k / 64] |= 1ull << (k % 64);
		}
		wce = big, wce_count = ones(top), wz = false;
		for (int k : zs) wz |= (big[k / 64] >> (k % 64)) & 1;
	}
};

// The same on 512-bit registers, for a register of eight words on a processor
// with AVX-512BW and GFNI. A block is 512 assignments and a digit again fills
// eight registers. The unpack instructions work within each 128 bits, as on
// AVX2: the bytes of a register hold the assignments in another order, the same
// one for every digit, and no sum depends on it.
struct DigitSums8
{
	const int K, ND, NP;			 // slices of |e|, digits, pairs of digits d <= f
	uint64_t *mem;					 // registers: a[K], D[8 ND], s32[NP], d64[ND]
	std::vector<uint64_t> sum, prod; // the totals of a digit and of a pair, after finish()
	uint32_t pending = 0;			 // blocks in s32 since the last flush
	std::vector<char> live;			 // the digits to sum on a block: those not 0 on every assignment, or none
	// the costs as on AVX2, with a pair counted by vpopcntq (AVX-512 VPOPCNTDQ; without it, digits only):
	// mem has 3 K registers more, for the totals of the pairs
	enum { DIGIT_COST = 40, PRODUCT_COST = 24, PAIR_COST = PAIR_COST_512 };
	// A block with no negative error has |e| = e, and a slice of e that is the constant 0 is then not read.
	// Where few slices are set on a block, the sums come from the ones of the slices and of their pairs,
	// as without digits: slice i alone gives the sum of |e| and 2^(2i) of the sum of e^2, and a pair
	// i < j gives 2^(i + j + 1), so the pairs of one i + j share a total.
	std::vector<int> nz, zs, at, lv;   // the slices that are not the constant 0 and those that are; where
									   // the slices of each digit begin in nz; the slices set on a block
	std::vector<int> most;			   // by the digits alive: up to this many pairs are counted in their place
	std::vector<uint64_t> alone, both; // the ones of slice i, and of the pairs i < j by i + j
	bool pairs, dirty = false;		   // pairs are counted at all; a[k] of a slice k in zs may not be 0
	int miss = 0, rest = 0;			   // after a block that took the digits, the slices are not looked at for a while
	std::vector<int> all;			   // every slice
	std::vector<const uint64_t *> slot; // where the slices in nz are, from the first block on
	bool wz = false;				   // the largest |e| so far has a bit at a slice in zs

	// mode: 0 never counts pairs, 2 always does, any other value takes the cheaper by the costs; can: the processor can count them
	void slices(const std::vector<char> &zero, int mode, bool can)
	{
		for (int k = 0; k < K; ++k) (zero[k] ? zs : nz).push_back(k), all.push_back(k);
		at.assign(ND + 1, 0);
		for (int k : nz) ++at[k / 7 + 1];
		for (int d = 0; d < ND; ++d) at[d + 1] += at[d];
		lv.assign(K, 0), alone.assign(K, 0), both.assign(2 * K, 0);
		pairs = can && mode != 0;
		for (int d = 0; d <= ND; ++d) most.push_back(mode == 2 ? INT_MAX : (d * DIGIT_COST + d * (d + 1) / 2 * PRODUCT_COST) / PAIR_COST);
	}
	// whether w has a bit from lo up to hi - 1
	static bool bits(const std::vector<uint64_t> &w, int lo, int hi)
	{
		while (lo < hi)
		{
			const int end = std::min(hi, (lo | 63) + 1); // within one word
			uint64_t m = ~0ull << (lo & 63);
			if (end & 63) m &= ~(~0ull << (end & 63));
			if (w[lo >> 6] & m) return true;
			lo = end;
		}
		return false;
	}
	// the totals of the pairs into ones[i * K + j], i <= j: those of one i + j go to one pair of that sum
	void pairs_into(std::vector<uint64_t> &ones) const
	{
		for (int i = 0; i < K; ++i) ones[(size_t)i * K + i] += alone[i];
		for (int s = 1; s <= 2 * K - 3; ++s)
		{
			const int i = std::max(0, s - (K - 1));
			ones[(size_t)i * K + s - i] += both[s];
		}
	}

	DigitSums8(int k, const std::vector<char> &zero, int mode) : K(k), ND((k + 6) / 7), NP(ND * (ND + 1) / 2), sum(ND, 0), prod(NP, 0), live(ND, 0)
	{
		const size_t bytes = (size_t)(4 * K + 9 * ND + NP) * 64;
		mem = (uint64_t *)std::aligned_alloc(64, bytes);
		std::memset(mem, 0, bytes);
		slices(zero, mode, __builtin_cpu_supports("avx512vpopcntdq"));
	}
	~DigitSums8() { std::free(mem); }
	DigitSums8(const DigitSums8 &) = delete;

	__attribute__((target("avx512f,popcnt"))) static uint64_t ones(__m512i x)
	{
		uint64_t q[8], n = 0;
		_mm512_storeu_si512(q, x);
		for (int i = 0; i < 8; ++i) n += _mm_popcnt_u64(q[i]);
		return n;
	}
	// a 32-bit part of s32 grows by at most 8 * 4 * 127^2 a block, as on AVX2: 4096 blocks fit
	__attribute__((target("avx512f"))) void flush()
	{
		__m512i *s32 = (__m512i *)mem + K + 8 * ND;
		for (int p = 0; p < NP; ++p)
		{
			const __m512i x = s32[p]; // its sixteen 32-bit parts, widened to 64 bits and added, not through memory
			prod[p] += (uint64_t)_mm512_reduce_add_epi64(
				_mm512_add_epi64(_mm512_cvtepu32_epi64(_mm512_castsi512_si256(x)), _mm512_cvtepu32_epi64(_mm512_extracti64x4_epi64(x, 1))));
			s32[p] = _mm512_setzero_si512();
		}
		pending = 0;
	}
	__attribute__((target("avx512f"))) void finish()
	{
		flush();
		const __m512i *d64 = (const __m512i *)mem + K + 8 * ND + NP;
		for (int d = 0; d < ND; ++d) sum[d] = (uint64_t)_mm512_reduce_add_epi64(d64[d]);
		const __m512i *al = d64 + ND, *bo = al + K;
		for (int i = 0; i < K; ++i) alone[i] = (uint64_t)_mm512_reduce_add_epi64(al[i]);
		for (int i = 0; i < 2 * K; ++i) both[i] = (uint64_t)_mm512_reduce_add_epi64(bo[i]);
	}
	// the ones of the nl slices l and of their pairs
	__attribute__((target("avx512f,avx512vpopcntdq"))) void count(const int *l, int nl)
	{
		__m512i *a = (__m512i *)mem, *al = a + K + 9 * ND + NP, *bo = al + K;
		for (int i = 0; i < nl; ++i)
		{
			const __m512i x = a[l[i]];
			al[l[i]] = _mm512_add_epi64(al[l[i]], _mm512_popcnt_epi64(x));
			for (int j = i + 1; j < nl; ++j) bo[l[i] + l[j]] = _mm512_add_epi64(bo[l[i] + l[j]], _mm512_popcnt_epi64(_mm512_and_si512(x, a[l[j]])));
		}
	}
	// the digits alive on the block, their sums and the sums of their products
	__attribute__((target("avx512f,avx512bw,gfni"))) __attribute__((always_inline)) inline void digits()
	{
		__m512i *a = (__m512i *)mem, *D = a + K, *s32 = D + 8 * ND, *d64 = s32 + NP;
		const __m512i zero = _mm512_setzero_si512();
		// the digits: byte 0 of a word is the empty eighth slice and byte j is slice 7d + 7 - j, as on AVX2
		const __m512i ident = _mm512_set1_epi64((long long)0x8040201008040201ull), one16 = _mm512_set1_epi16(1);
		for (int d = 0; d < ND; ++d)
		{
			if (!live[d]) continue;
			__m512i r[8], u[8], v[8];
			r[0] = zero;
			for (int j = 1; j < 8; ++j) r[j] = 7 * d + 7 - j < K ? a[7 * d + 7 - j] : zero;
			for (int j = 0; j < 4; ++j) u[2 * j] = _mm512_unpacklo_epi8(r[2 * j], r[2 * j + 1]), u[2 * j + 1] = _mm512_unpackhi_epi8(r[2 * j], r[2 * j + 1]);
			for (int j = 0; j < 2; ++j)
			{
				v[4 * j] = _mm512_unpacklo_epi16(u[4 * j], u[4 * j + 2]), v[4 * j + 1] = _mm512_unpackhi_epi16(u[4 * j], u[4 * j + 2]);
				v[4 * j + 2] = _mm512_unpacklo_epi16(u[4 * j + 1], u[4 * j + 3]), v[4 * j + 3] = _mm512_unpackhi_epi16(u[4 * j + 1], u[4 * j + 3]);
			}
			for (int j = 0; j < 4; ++j)
			{
				D[d * 8 + 2 * j] = _mm512_gf2p8affine_epi64_epi8(ident, _mm512_unpacklo_epi32(v[j], v[j + 4]), 0);
				D[d * 8 + 2 * j + 1] = _mm512_gf2p8affine_epi64_epi8(ident, _mm512_unpackhi_epi32(v[j], v[j + 4]), 0);
			}
		}
		int p = 0;
		for (int d = 0; d < ND; ++d)
		{
			if (!live[d])
			{
				p += ND - d;
				continue;
			}
			__m512i sd = d64[d];
			for (int c = 0; c < 8; ++c) sd = _mm512_add_epi64(sd, _mm512_sad_epu8(D[d * 8 + c], zero));
			d64[d] = sd;
			for (int f = d; f < ND; ++f, ++p)
			{
				if (!live[f]) continue;
				__m512i sp = s32[p];
				for (int c = 0; c < 8; ++c) sp = _mm512_add_epi32(sp, _mm512_madd_epi16(_mm512_maddubs_epi16(D[d * 8 + c], D[f * 8 + c]), one16));
				s32[p] = sp;
			}
		}
		if (++pending == 4096) flush();
	}
	// one block: E[k] is slice k of e (two's complement, the sign at K - 1), valid the assignments that count
	__attribute__((target("avx512f,avx512bw,gfni,popcnt")))
	void block(const uint64_t *const *E, const uint64_t *valid, uint64_t &nonzero, std::vector<uint64_t> &wce, uint64_t &wce_count,
			   std::vector<uint64_t> &big)
	{
		__m512i *const a = (__m512i *)mem;
		const __m512i zero = _mm512_setzero_si512(), val = _mm512_loadu_si512(valid);
		const int K = this->K, ND = this->ND, nn = (int)nz.size();
		const bool dense = nn == K; // no slice is the constant 0: every block has every slice read
		const int *const nzp = nz.data(), *const atp = at.data();
		int *const l = lv.data();
		char *const alive = live.data();
		__m512i any = zero;
		if (slot.empty())
			for (int q = 0; q < nn; ++q) slot.push_back(E[nzp[q]]); // the same on every block
		const uint64_t *const *const En = slot.data();
		for (int q = 0; q < nn; ++q) any = _mm512_or_si512(any, _mm512_loadu_si512(En[q]));
		any = _mm512_and_si512(any, val);
		if (!_mm512_test_epi64_mask(any, any)) return;
		nonzero += ones(any);
		// The slices of |e|. With look, those that are set on the block are listed in l: where they
		// are few, the ones of their pairs are fewer instructions than the digits.
		const __m512i sg = _mm512_loadu_si512(E[K - 1]);
		const bool neg = _mm512_test_epi64_mask(sg, val) != 0, look = pairs && !rest;
		int nl = 0;
		if (neg)
		{
			// |e| = (e ^ s) + s: x = e ^ s is 0 at the sign's position, whose bit of |e| is the carry
			__m512i carry = _mm512_and_si512(sg, val);
			if (look)
				for (int k = 0; k < K; ++k)
				{
					const __m512i x = _mm512_ternarylogic_epi64(_mm512_loadu_si512(E[k]), sg, val, 0x28);
					const __m512i t = _mm512_xor_si512(x, carry);
					a[k] = t;
					carry = _mm512_and_si512(carry, x);
					l[nl] = k, nl += _mm512_test_epi64_mask(t, t) != 0;
				}
			else
				for (int k = 0; k < K; ++k)
				{
					const __m512i x = _mm512_ternarylogic_epi64(_mm512_loadu_si512(E[k]), sg, val, 0x28);
					a[k] = _mm512_xor_si512(x, carry);
					carry = _mm512_and_si512(carry, x);
				}
			dirty = true;
		}
		else
		{
			// no negative error: |e| = e, and its slices that are the constant 0 stay at 0 and are not read
			if (dirty)
			{
				for (int k : zs) a[k] = zero;
				dirty = false;
			}
			if (look)
				for (int q = 0; q < nn; ++q)
				{
					const __m512i t = _mm512_and_si512(_mm512_loadu_si512(En[q]), val);
					a[nzp[q]] = t;
					l[nl] = nzp[q], nl += _mm512_test_epi64_mask(t, t) != 0;
				}
			else if (dense)
				for (int k = 0; k < K; ++k) a[k] = _mm512_and_si512(_mm512_loadu_si512(E[k]), val);
			else
				for (int q = 0; q < nn; ++q) a[nzp[q]] = _mm512_and_si512(_mm512_loadu_si512(En[q]), val);
		}
		bool counted = false;
		if (look)
		{
			// The digits alive, from the list, which is in rising order. A memset of alive here would be
			// a masked store, and the reads of alive after it would wait for it on every block.
			int digits_alive = 0;
			for (int i = 0, last = -1; i < nl; ++i)
			{
				const int d = l[i] / 7;
				digits_alive += d != last, last = d;
			}
			if (nl * (nl + 1) / 2 > most[digits_alive])
			{
				rest = miss = std::min(2 * miss + 1, 63);
				for (int d = 0, i = 0; d < ND; ++d)
				{
					const int from = i;
					while (i < nl && l[i] < 7 * d + 7) ++i;
					alive[d] = i > from;
				}
			}
			else
			{
				miss = 0, counted = true;
				count(l, nl);
			}
		}
		else
		{
			// the digits that are not 0 on every assignment of the block: only they are transposed and summed
			if (rest) --rest;
			if (neg || dense)
				for (int d = 0; d < ND; ++d)
				{
					__m512i t = a[7 * d];
					for (int k = 7 * d + 1; k < 7 * d + 7 && k < K; ++k) t = _mm512_or_si512(t, a[k]);
					alive[d] = _mm512_test_epi64_mask(t, t) != 0;
				}
			else
				for (int d = 0; d < ND; ++d)
				{
					__m512i t = zero;
					for (int q = atp[d]; q < atp[d + 1]; ++q) t = _mm512_or_si512(t, a[nzp[q]]);
					alive[d] = _mm512_test_epi64_mask(t, t) != 0;
				}
		}
		if (!counted) digits();
		// The largest |e|. Few blocks reach the largest so far, so the block is first compared with
		// it from the top bit down: eq are the assignments that equal it down to bit k. An assignment
		// with a 1 where it has a 0 is above it, and with none left to equal it the block is done.
		// Only the slices c that may be set are looked at. Where the largest so far has a bit at a
		// slice between two of them, no assignment of the block equals it from there on.
		const int *const c = look ? l : neg ? all.data() : nzp;
		const int n = look ? nl : neg ? K : nn;
		const bool gaps = look || (!neg && wz);
		bool above = false;
		__m512i eq = val;
		int hi = K; // the slices from hi up are done
		if (!look && (neg || dense)) // every slice was read and none is left out: no list and no gap
			for (int k = K; k-- > 0;)
			{
				const bool some = _mm512_test_epi64_mask(eq, a[k]) != 0;
				if ((wce[k >> 6] >> (k & 63)) & 1)
				{
					eq = _mm512_and_si512(eq, a[k]);
					if (!some) break;
				}
				else if (some)
				{
					above = true;
					break;
				}
			}
		else
			for (int q = n; q-- > 0;)
			{
				const int k = c[q];
				if (gaps && bits(wce, k + 1, hi)) break;
				hi = k;
				const __m512i hit = _mm512_and_si512(eq, a[k]);
				const bool some = _mm512_test_epi64_mask(hit, hit) != 0;
				if ((wce[k >> 6] >> (k & 63)) & 1)
				{
					eq = hit;
					if (!some) break;
				}
				else if (some)
				{
					above = true;
					break;
				}
			}
		if (!above)
		{
			if (gaps && bits(wce, 0, hi)) return; // a bit of the largest so far at a slice that is 0 on the block
			if (_mm512_test_epi64_mask(eq, eq) != 0) wce_count += ones(eq);
			return;
		}
		// a new largest |e|: its bits from the top down, and the assignments that have it
		__m512i top = any;
		std::fill(big.begin(), big.end(), 0);
		for (int q = n; q-- > 0;)
		{
			const int k = c[q];
			const __m512i t = _mm512_and_si512(top, a[k]);
			if (_mm512_test_epi64_mask(t, t) != 0) top = t, big[k / 64] |= 1ull << (k % 64);
		}
		wce = big, wce_count = ones(top), wz = false;
		for (int k : zs) wz |= (big[k / 64] >> (k % 64)) & 1;
	}
};
#endif

struct Big
{
	std::vector<uint64_t> w; // least significant first
	// += x * 2^shift
	void add(uint64_t x, int shift)
	{
		u128 c = (u128)x << (shift % 64);
		for (size_t i = shift / 64; c; ++i)
		{
			if (i >= w.size()) w.resize(i + 1, 0);
			c += w[i];
			w[i] = (uint64_t)c;
			c >>= 64;
		}
	}
	Big plus(const Big &b) const
	{
		Big r = *this;
		for (size_t i = 0; i < b.w.size(); ++i) r.add(b.w[i], 64 * i);
		return r;
	}
	Big shl(int s) const
	{
		Big r;
		for (size_t i = 0; i < w.size(); ++i) r.add(w[i], 64 * i + s);
		return r;
	}
	double value() const
	{
		double d = 0;
		for (size_t i = w.size(); i-- > 0;) d = d * 18446744073709551616.0 + (double)w[i];
		return d;
	}
	std::string str() const
	{
		std::vector<uint64_t> q = w;
		std::string d;
		while (!q.empty() && !q.back()) q.pop_back();
		while (!q.empty())
		{
			u128 r = 0;
			for (size_t i = q.size(); i-- > 0;)
			{
				const u128 cur = r << 64 | q[i];
				q[i] = (uint64_t)(cur / 10000000000000000000ull), r = cur % 10000000000000000000ull;
			}
			while (!q.empty() && !q.back()) q.pop_back();
			std::string part = std::to_string((uint64_t)r);
			if (!q.empty()) part.insert(0, 19 - part.size(), '0');
			d.insert(0, part);
		}
		return d.empty() ? "0" : d;
	}
};

// What the schedule counts, in instructions: the call of a fragment; the copy of
// one register to or from a table that stays in the cache, and one that does
// not; the first write of a byte of a table; the least a table must save.
#ifndef SCHEDULE_COSTS
#define SCHEDULE_COSTS 16, 3, 24, 1.0, 8
#endif
static const double schedule_costs[5] = {SCHEDULE_COSTS};
static const double CALL = schedule_costs[0], COPY = schedule_costs[1], COPY_FAR = schedule_costs[2], TOUCH = schedule_costs[3], LEAST = schedule_costs[4];
static const double NEAR_BYTES = 1 << 20;

// the bits of x that mask selects, packed
static inline uint64_t gather(uint64_t x, uint64_t mask)
{
#if defined(__BMI2__)
	return _pext_u64(x, mask);
#else
	uint64_t y = 0;
	for (int k = 0; mask; mask &= mask - 1, ++k) y |= (x >> __builtin_ctzll(mask) & 1) << k;
	return y;
#endif
}

// Instructions that run together. A group runs on the blocks whose number
// changed in bit `level` or a higher one. One with a table runs only the
// first time the bits of its mask take a value, and keeps what it leaves in
// memory; on the other blocks that is copied back from the table.
struct Group
{
	int level = 0;
	uint64_t mask = 0;         // with a table: the bits of the block number its values depend on
	std::vector<int> ops, err; // its instructions, in order, and the error bits it stores
	int slot = 0, width = 0;   // what it leaves for the others: slots slot .. slot + width - 1
	size_t entry = 0;
	Jit::Code code = nullptr;
	uint64_t *table = nullptr; // width registers for each value of the masked bits
};

struct Schedule
{
	int no = 0;                          // inputs that are bits of the block number
	std::vector<int> inside, at;         // the inputs that vary inside a register; the input at each bit of the block number
	std::vector<Group> groups;           // in the order they run
	std::vector<std::vector<int>> steps; // steps[c]: the groups to run when c is the highest bit that changed
	std::vector<int> eslot;              // the slot of each error bit
	std::vector<char> ezero;             // the error bits that are the constant 0
	int slots = 0, tables = 0;
	double table_bytes = 0, share = 1; // share: instructions run a block, of all of them, as the schedule counts
	std::vector<std::string> notes;    // the schedule in words, when asked for
};

// The inputs that are the bits of the block number, bit 0 first, when those
// of the mask `inside` are inside a register: bit 0 goes to the input that
// reaches the fewest instructions, bit 1 to the one that reaches the fewest
// more, and so on. sup[n + i] is the mask of the inputs that instruction i
// depends on. With lev, each instruction's level too: the lowest bit it
// depends on, or the number of bits where it depends on none.
static std::vector<int> block_order(const std::vector<uint64_t> &sup, int n, int G, uint64_t inside, std::vector<int> *lev = nullptr)
{
	std::vector<int> at, more(n, 0);
	std::vector<char> reached(G, 0);
	const int no = n - __builtin_popcountll(inside);
	if (lev) lev->assign(G, no);
	for (int i = 0; i < G; ++i)
		for (uint64_t x = sup[n + i]; x; x &= x - 1) ++more[__builtin_ctzll(x)];
	uint64_t placed = inside;
	for (int p = 0; p < no; ++p)
	{
		int best = -1;
		for (int v = 0; v < n; ++v)
			if (!(placed >> v & 1) && (best < 0 || more[v] < more[best])) best = v;
		placed |= 1ull << best, at.push_back(best);
		for (int i = 0; i < G; ++i)
			if (!reached[i] && (sup[n + i] >> best & 1))
			{
				reached[i] = 1;
				if (lev) (*lev)[i] = p;
				for (uint64_t x = sup[n + i]; x; x &= x - 1) --more[__builtin_ctzll(x)];
			}
	}
	return at;
}

// What is computed when. A block is one register of assignments: the inputs
// in `inside` take every value inside it, the others are the bits of the
// block's number, which counts up. A value changes only when an input it
// depends on does, so:
//  - The inputs inside a register are the first ones of mp, which main put
//    there (see inside_trial). Which inputs share a register decides how much
//    work the error takes (a register without an error is skipped), so here
//    the registers stay what they are and only their order changes.
//  - Bit 0 of the number, which changes every block, goes to the input that
//    reaches the fewest instructions, bit 1 to the one that reaches the fewest
//    more, and so on.
//  - An instruction's level is the lowest bit it depends on. Those of a level
//    are one fragment of code, run when that bit or a higher one changed: once
//    in 2^level blocks. A level with few instructions joins the next lower.
//  - Where the inputs of some instructions are not the highest bits, their
//    values come back many times. Those whose bits lie in a mask M get a
//    table of 2^|M| entries, picked while one saves more than it costs and
//    the tables fit in `budget` bytes: the candidates are the instructions'
//    own masks, the best one first.
// The fragments are generated into jit, the groups in the order they must run:
// what depends on no bit (once), the tables as they were picked (a later one
// may read an earlier one, never the reverse), the levels from the highest.
// Without the cache, every instruction is of level 0 and there is no table.
static Schedule schedule(const Mapped &mp, const Target &tg, Jit &jit, bool cache, double budget, int show)
{
	Schedule P;
	const int n = mp.n, G = mp.ops.size(), K = mp.outs.size();
	const int no = P.no = std::max(0, n - (6 + __builtin_ctz(tg.words)));
	const double reg_bytes = 8.0 * tg.words;

	// the inputs each value depends on, and the order of the inputs
	std::vector<uint64_t> sup(n + G, 0);
	for (int v = 0; v < n; ++v) sup[v] = 1ull << v;
	for (int i = 0; i < G; ++i)
		for (int j = 0; j < mp.ops[i].k; ++j) sup[n + i] |= sup[mp.ops[i].in[j]];
	std::vector<int> bit(n, -1);
	P.at = block_order(sup, n, G, (1ull << (n - no)) - 1);
	for (int p = 0; p < no; ++p) bit[P.at[p]] = p;
	for (int v = 0; v < n; ++v)
		if (bit[v] < 0) P.inside.push_back(v);

	// the bits of the block number each value depends on; for an
	// instruction, those of the instructions that read it too
	std::vector<uint64_t> pm(n + G, 0), readers(G, 0);
	std::vector<int> errs(G, 0);
	for (int v = 0; v < n; ++v)
		if (bit[v] >= 0) pm[v] = 1ull << bit[v];
	for (int i = 0; i < G; ++i)
		for (int j = 0; j < mp.ops[i].k; ++j) pm[n + i] |= pm[mp.ops[i].in[j]];
	for (int i = 0; i < G; ++i)
		for (int j = 0; j < mp.ops[i].k; ++j)
			if (mp.ops[i].in[j] >= n) readers[mp.ops[i].in[j] - n] |= pm[n + i];
	for (const Output &o : mp.outs)
		if (o.val >= n) ++errs[o.val - n];
	if (!cache)
		for (int i = 0; i < G; ++i) pm[n + i] |= 1;
	auto level = [&](uint64_t m) { return m ? __builtin_ctzll(m) : no; };

	// the tables
	std::vector<int> table_of(G, -1);
	std::vector<uint64_t> masks;
	if (cache && budget > 0 && no > 1)
	{
		struct Worth
		{
			double gain, bytes;
		};
		// a table for the mask M: it takes the instructions within M that no
		// table has yet, and keeps those read from outside M
		auto worth = [&](uint64_t M) {
			double saved = 0;
			int ops = 0, width = 0;
			for (int i = 0; i < G; ++i)
			{
				const uint64_t x = pm[n + i];
				if (table_of[i] >= 0 || !x || (x & ~M)) continue;
				saved += std::ldexp(1.0, -__builtin_ctzll(x)), ++ops, width += ((readers[i] & ~M) != 0) + errs[i];
			}
			const int bits = __builtin_popcountll(M);
			const double bytes = std::ldexp(width * reg_bytes, bits);
			const double a_run = CALL + width * (bytes <= NEAR_BYTES ? COPY : COPY_FAR);
			return Worth{saved - std::ldexp((double)ops, bits - no) - std::ldexp(a_run, -__builtin_ctzll(M)) - std::ldexp(bytes * TOUCH, -no), bytes};
		};
		std::map<uint64_t, double> own; // each mask, and what its own instructions cost now
		for (int i = 0; i < G; ++i)
		{
			const uint64_t x = pm[n + i];
			if (x && __builtin_popcountll(x) < no && std::ldexp(reg_bytes, __builtin_popcountll(x)) <= budget) own[x] += std::ldexp(1.0, -__builtin_ctzll(x));
		}
		std::vector<std::pair<double, uint64_t>> cand;
		for (auto &c : own) cand.push_back({c.second, c.first});
		// many masks on many instructions: the heaviest masks only
		const size_t most = std::max<size_t>(64, 3e8 / std::max(1, G));
		if (cand.size() > most) std::partial_sort(cand.begin(), cand.begin() + most, cand.end(), std::greater<>()), cand.resize(most);
		std::priority_queue<std::pair<double, uint64_t>> best;
		for (auto &c : cand) best.push({worth(c.second).gain, c.second});
		double left = budget;
		while (!best.empty() && masks.size() < 64)
		{
			const uint64_t M = best.top().second;
			if (best.top().first < LEAST) break;
			best.pop();
			// what it is worth now that others were picked
			const Worth w = worth(M);
			if (w.bytes > left || w.gain < LEAST) continue;
			if (!best.empty() && w.gain < best.top().first)
			{
				best.push({w.gain, M});
				continue;
			}
			for (int i = 0; i < G; ++i)
				if (table_of[i] < 0 && pm[n + i] && !(pm[n + i] & ~M)) table_of[i] = masks.size();
			masks.push_back(M), left -= w.bytes;
		}
	}

	// the levels: instructions without a table, and the error bits that are
	// an input or a constant
	std::vector<std::vector<int>> at_level(no + 1), err_level(no + 1);
	std::vector<Group> tables(masks.size());
	for (size_t t = 0; t < masks.size(); ++t) tables[t].mask = masks[t], tables[t].level = level(masks[t]);
	for (int i = 0; i < G; ++i)
		if (table_of[i] >= 0) tables[table_of[i]].ops.push_back(i);
		else at_level[level(pm[n + i])].push_back(i);
	for (int k = 0; k < K; ++k)
	{
		const int v = mp.outs[k].val;
		if (v >= n && table_of[v - n] >= 0) tables[table_of[v - n]].err.push_back(k);
		else err_level[v < 0 ? no : level(pm[v])].push_back(k);
	}
	for (int L = no - 1; L > 0; --L)
		if (at_level[L].size() < CALL)
		{
			at_level[L - 1].insert(at_level[L - 1].end(), at_level[L].begin(), at_level[L].end());
			err_level[L - 1].insert(err_level[L - 1].end(), err_level[L].begin(), err_level[L].end());
			at_level[L].clear(), err_level[L].clear();
			std::sort(at_level[L - 1].begin(), at_level[L - 1].end());
		}
	auto add_level = [&](int L) {
		if (at_level[L].empty() && err_level[L].empty()) return;
		Group g;
		g.level = L, g.ops.swap(at_level[L]), g.err.swap(err_level[L]);
		P.groups.push_back(std::move(g));
	};
	add_level(no);
	for (Group &g : tables) P.groups.push_back(std::move(g));
	for (int L = no - 1; L >= 0; --L) add_level(L);

	// the slots: a value read by another group, and each error bit
	std::vector<int> group_of(G, -1), kept(G, -1);
	std::vector<char> shared(G, 0);
	for (size_t gi = 0; gi < P.groups.size(); ++gi)
		for (int i : P.groups[gi].ops) group_of[i] = gi;
	for (int i = 0; i < G; ++i)
		for (int j = 0; j < mp.ops[i].k; ++j)
			if (mp.ops[i].in[j] >= n && group_of[mp.ops[i].in[j] - n] != group_of[i]) shared[mp.ops[i].in[j] - n] = 1;
	int next = n;
	P.eslot.assign(K, -1);
	P.ezero.assign(K, 0);
	for (int k = 0; k < K; ++k) P.ezero[k] = mp.outs[k].val < 0 && !mp.outs[k].inv;
	double run = 0;
	for (Group &g : P.groups)
	{
		g.slot = next;
		for (int i : g.ops)
			if (shared[i]) kept[i] = next++;
		for (int k : g.err) P.eslot[k] = next++;
		g.width = next - g.slot;
		if (g.mask)
		{
			const int bits = __builtin_popcountll(g.mask);
			const double bytes = std::ldexp(g.width * reg_bytes, bits);
			g.table = (uint64_t *)std::malloc((size_t)bytes);
			if (!g.table) die("no memory for a table");
			++P.tables, P.table_bytes += bytes;
			run += std::ldexp((double)g.ops.size(), bits - no) + std::ldexp(CALL + g.width * COPY, -g.level);
		}
		else if (g.level < no) run += std::ldexp(g.ops.size() + CALL, -g.level);
	}
	P.share = G ? run / G : 0;

	// when a group runs, in words
	auto when = [&](const Group &g) {
		const std::string often = g.level ? fmt("one block in %llu", 1ull << g.level) : "every block";
		if (g.mask) return fmt("table of %llu entries on bits 0x%llx, in ", 1ull << __builtin_popcountll(g.mask), (unsigned long long)g.mask) + often;
		return g.level == no ? fmt("level %d, in the first block only", g.level) : fmt("level %d, in ", g.level) + often;
	};
	// the listing: the slots that the groups are given and those they leave
	if (asm_out)
	{
		fprintf(asm_out, "%s A group is a function void group<g>(uint64_t *V). V, in %s, is the memory of\n%s the values, %d bytes a slot. Before the groups run, sim fills the inputs:\n",
				remark, values_reg, remark, 8 * tg.words);
		for (size_t i = 0; i < P.inside.size(); ++i)
			fprintf(asm_out, "%s   slot %-5d %-15s bit %zu of an assignment's place in the register\n", remark, P.inside[i], mp.name[P.inside[i]].c_str(), i);
		for (int p = 0; p < no; ++p)
			fprintf(asm_out, "%s   slot %-5d %-15s bit %d of the block number\n", remark, P.at[p], mp.name[P.at[p]].c_str(), p);
		fprintf(asm_out, "%s After them it reads the bits of the error, the last one the sign:\n", remark);
		for (int k = 0; k < K; ++k)
		{
			const Output &o = mp.outs[k];
			const std::string s = o.val < 0 ? (o.inv ? "1" : "0, never written: the memory starts as zeros") : o.inv ? flip(mp.name[o.val]) : mp.name[o.val];
			fprintf(asm_out, "%s   slot %-5d error bit %d = %s\n", remark, P.eslot[k], k, s.c_str());
		}
		fprintf(asm_out, "\t.text\n");
	}

	// the schedule in words: x<i> is input i of the circuit, v<i> the value of instruction i
	if (show)
	{
		auto inputs = [&](const std::vector<int> &xs) {
			std::string s;
			for (int v : xs) s += " " + std::to_string(mp.in[v]);
			return s;
		};
		P.notes.push_back("schedule: inputs inside a register:" + inputs(P.inside));
		if (no) P.notes.push_back("schedule: inputs at bits 0 to " + std::to_string(no - 1) + " of the block number:" + inputs(P.at));
		std::vector<int> by(no + 1, 0);
		for (int i = 0; i < G; ++i) ++by[level(pm[n + i])];
		std::string s = "schedule: instructions at levels 0 to " + std::to_string(no) + ":";
		for (int c : by) s += " " + std::to_string(c);
		P.notes.push_back(s);
		for (size_t gi = 0; gi < P.groups.size(); ++gi)
		{
			const Group &g = P.groups[gi];
			char line[256];
			snprintf(line, sizeof line, "schedule: group %zu: %s: instructions %zu, values kept %d, error bits %zu", gi, when(g).c_str(), g.ops.size(),
					 g.width - (int)g.err.size(), g.err.size());
			P.notes.push_back(line);
		}
	}
	if (show > 1)
	{
		static const char *const names[] = {"", "and", "or", "xor", "andn", "orn", "xor3", "bcax", "mux", "tern"};
		auto name = [&](int v) { return v < n ? "x" + std::to_string(mp.in[v]) : "v" + std::to_string(v - n); };
		for (int i = 0; i < G; ++i)
		{
			const Op &o = mp.ops[i];
			std::string s = "schedule: v" + std::to_string(i) + " = " + names[o.kind] + "(";
			for (int j = 0; j < o.k; ++j) s += (j ? ", " : "") + name(o.in[j]);
			s += "): bits";
			for (uint64_t x = pm[n + i]; x; x &= x - 1) s += " " + std::to_string(__builtin_ctzll(x));
			if (!pm[n + i]) s += " -";
			P.notes.push_back(s + ", level " + std::to_string(level(pm[n + i])) + ", group " + std::to_string(group_of[i]));
		}
		std::string s = "schedule: error bits 0 to " + std::to_string(K - 1) + ":";
		for (const Output &o : mp.outs) s += o.val < 0 ? (o.inv ? " 1" : " 0") : std::string(o.inv ? " ~" : " ") + name(o.val);
		P.notes.push_back(s);
	}

	// the code of each group: its instructions on its own values, what it
	// reads from memory first
	std::vector<int> local(n + G, -1), seen(n + G, -1);
	for (size_t gi = 0; gi < P.groups.size(); ++gi)
	{
		Group &g = P.groups[gi];
		Mapped f;
		std::vector<int> in_slot, out_slot;
		auto read = [&](int v) {
			if (v < 0 || (v >= n && group_of[v - n] == (int)gi) || seen[v] == (int)gi) return;
			seen[v] = gi, local[v] = f.n++, in_slot.push_back(v < n ? v : kept[v - n]);
			if (asm_out) f.name.push_back(mp.name[v]);
		};
		for (int i : g.ops)
			for (int j = 0; j < mp.ops[i].k; ++j) read(mp.ops[i].in[j]);
		for (int k : g.err) read(mp.outs[k].val);
		for (size_t x = 0; x < g.ops.size(); ++x) local[n + g.ops[x]] = f.n + x;
		for (int i : g.ops)
		{
			Op o = mp.ops[i];
			o.out = local[n + i];
			for (int j = 0; j < o.k; ++j) o.in[j] = local[o.in[j]];
			f.ops.push_back(o);
			if (asm_out) f.name.push_back(mp.name[n + i]), f.gates.push_back(mp.gates[i]);
			if (!shared[i]) continue;
			f.outs.push_back({o.out, false}), out_slot.push_back(kept[i]);
			if (asm_out) f.out_is.push_back("for the other groups");
		}
		for (int k : g.err)
		{
			const Output &o = mp.outs[k];
			f.outs.push_back({o.val < 0 ? -1 : local[o.val], o.inv}), out_slot.push_back(P.eslot[k]);
			if (asm_out) f.out_is.push_back("error bit " + std::to_string(k));
		}
		if (asm_out)
			jit.head = fmt("\n%s group %zu: %s: %zu instructions for the gates\n\t.globl group%zu\ngroup%zu:\n", remark, gi, when(g).c_str(), g.ops.size(), gi, gi);
		g.entry = jit.generate(f, in_slot, out_slot, next);
	}
	P.slots = std::max(next, jit.most);
	const uint8_t *base = jit.seal();
	for (Group &g : P.groups) g.code = (Jit::Code)(base + g.entry);
	P.steps.resize(no + 1);
	for (int c = 0; c <= no; ++c)
		for (size_t gi = 0; gi < P.groups.size(); ++gi)
			if (P.groups[gi].level <= c) P.steps[c].push_back(gi);
	return P;
}

// The inputs first .. first + count - 1 become inputs 0 .. count - 1; the
// others keep their order after them.
static void inputs_first(Mapped &mp, int first, int count)
{
	const int n = mp.n;
	auto to = [&](int v) { return v < first ? v + count : v < first + count ? v - first : v; };
	for (Op &o : mp.ops)
		for (int j = 0; j < o.k; ++j)
			if (o.in[j] < n) o.in[j] = to(o.in[j]);
	for (Output &o : mp.outs)
		if (o.val >= 0 && o.val < n) o.val = to(o.val);
	std::vector<int> in(n);
	for (int v = 0; v < n; ++v) in[to(v)] = mp.in[v];
	mp.in.swap(in);
	if (!mp.name.empty())
	{
		std::vector<std::string> name(n);
		for (int v = 0; v < n; ++v) name[to(v)] = mp.name[v];
		std::move(name.begin(), name.end(), mp.name.begin());
	}
}

// Which inputs go inside a register. The counts are the same for any choice,
// the time is not: a block where no assignment has an error is skipped, a
// digit of |e| that is 0 on a whole block costs nothing, and the inputs
// inside decide which assignments share a block. The choices tried are the
// runs of consecutive inputs, as the bits of a bus are next to each other in a
// file. Each is given the same SAMPLE blocks, the other inputs at random
// values, run by code without the cache (there any inputs may be the ones
// inside), and an estimate of what a block costs, in instructions:
//  - for the gates, what the levels of the schedule run a block;
//  - for the metrics, ERR for a block with an error and DIGIT for each digit
//    of |e| that is not 0 on it. These weights are rough: they are the times
//    of the 20-bit multiplier pair, in those of its instructions.
// The first inputs of the file stay unless another run is cheaper by 3%.
// Returns the first input of the run; cost: the estimate for the first
// inputs of the file over the one for that run.
enum : int { SAMPLE = 512 };
static int inside_trial(const Mapped &mp, const Target &tg, int K, double &cost)
{
	const int n = mp.n, G = mp.ops.size(), W = tg.words, ni = 6 + __builtin_ctz(W), no = n - ni;
	const double ERR = tg.cut > 2 ? 300 : 480, DIGIT = tg.cut > 2 ? 80 : 128;
	FILE *listing = asm_out;
	asm_out = nullptr;
	Jit jit(tg);
	const Schedule P = schedule(mp, tg, jit, false, 0, 0);
	asm_out = listing;
	uint64_t *V = (uint64_t *)std::aligned_alloc(64, (size_t)P.slots * 64);
	std::memset(V, 0, (size_t)P.slots * 64);
	std::vector<uint64_t> sup(n + G, 0);
	for (int v = 0; v < n; ++v) sup[v] = 1ull << v;
	for (int i = 0; i < G; ++i)
		for (int j = 0; j < mp.ops[i].k; ++j) sup[n + i] |= sup[mp.ops[i].in[j]];
	std::vector<const uint64_t *> E(K);
	for (int k = 0; k < K; ++k) E[k] = V + (size_t)P.eslot[k] * W;
	std::vector<uint64_t> digit(std::max(1, (K + 5) / 7));
	std::vector<int> lev;
	int best = 0;
	double least = 0, first = 0;
	for (int a = 0; a <= no; ++a)
	{
		block_order(sup, n, G, ((1ull << ni) - 1) << a, &lev);
		double gates = 0;
		for (int i = 0; i < G; ++i)
			if (lev[i] < no) gates += std::ldexp(1.0, -lev[i]);
		uint64_t errs = 0, digits = 0, seed = 0x243F6A8885A308D3ull;
		for (int s = 0; s < SAMPLE; ++s)
		{
			// the other inputs: the bits of a number that is the same for every choice
			uint64_t x = seed += 0x9E3779B97F4A7C15ull;
			x = (x ^ (x >> 30)) * 0xBF58476D1CE4E5B9ull, x = (x ^ (x >> 27)) * 0x94D049BB133111EBull, x ^= x >> 31;
			for (int v = 0; v < n; ++v)
				for (int w = 0; w < W; ++w)
					V[v * W + w] = v < a || v >= a + ni ? (x >> v & 1 ? ~0ull : 0) : v - a < 6 ? X[v - a] : ((w >> (v - a - 6)) & 1 ? ~0ull : 0);
			for (int gi : P.steps[no]) P.groups[gi].code(V);
			// the digits of |e|, nearly: where a bit of e differs from the sign, and the lowest one where e < 0
			uint64_t any = 0;
			std::fill(digit.begin(), digit.end(), 0);
			for (int w = 0; w < W; ++w)
			{
				const uint64_t sign = E[K - 1][w];
				any |= sign, digit[0] |= sign;
				for (int k = 0; k < K - 1; ++k) any |= E[k][w], digit[k / 7] |= E[k][w] ^ sign;
			}
			if (!any) continue;
			++errs;
			for (uint64_t d : digit) digits += d != 0;
		}
		const double c = gates + (ERR * errs + DIGIT * digits) / SAMPLE;
		if (a == 0) first = least = c;
		else if (c < least && c < 0.97 * first) least = c, best = a;
	}
	std::free(V);
	cost = least > 0 ? first / least : 1;
	return best;
}

// SIM_GPU=<gpus>: the gates and the metrics as one kernel of PTX, NVIDIA's
// virtual instruction set, compiled and run through the CUDA driver (libcuda,
// opened at run time: sim needs no CUDA toolkit to build or to run). The
// gates are covered as for AVX-512, a cut of three leaves for each lop3, the
// GPU's instruction for any function of three 32-bit words. A word holds 32
// assignments: the first five inputs are its lanes, the others are the bits of
// the word's number. The low `loop` bits of that number are counted by a loop
// in each thread and the high ones are the thread's chunk, so the schedule of
// the CPU applies inside a thread: an instruction of level q runs in the words
// whose number in the chunk is a multiple of 2^q, and one that depends on no
// loop bit once a chunk. The values stay in registers from word to word.
// The metrics: |e| bit-sliced as on the CPU, then made into digits of eight
// bits, one byte for each lane (an 8 x 8 transpose of bits in three rounds),
// so that dp4a forms the sums of the digits and of the products of two
// digits, four lanes an instruction. The largest |e| is held bit-sliced in
// registers, one for each bit of |e|, all ones or all zeros.
// Each warp writes one record: nonzero, the largest |e|, its count, the sums of
// the digits and those of the products of two digits.
struct GpuCode
{
	std::string ptx;
	int loop = 0, digits = 0; // the loop bits; digits of |e|
	double share = 1;         // instructions run a word, of all of them
	size_t record = 0;        // 64-bit words of a record
};

static GpuCode gpu_code(const Mapped &mp, int loop_wanted)
{
	GpuCode C;
	const int n = mp.n, G = mp.ops.size(), K = mp.outs.size();
	const int lanes = std::min(n, 5), no = n - lanes;
	const int D = C.digits = (K + 7) / 8, P = D * (D + 1) / 2;
	C.record = 3 + D + P;
	// A few words a thread: the values of the instructions that run less often than every word stay in
	// registers across the loop, and longer loops spill them (2^4 is fastest on mult16, mult20 and log2)
	const int L = C.loop = std::min(no, loop_wanted >= 0 ? loop_wanted : 4);

	// the order of the outer inputs, as on the CPU: bit 0 to the input that reaches the fewest instructions
	std::vector<uint64_t> sup(n + G, 0), pm(n + G, 0);
	for (int x = 0; x < n; ++x) sup[x] = 1ull << x;
	for (int i = 0; i < G; ++i)
		for (int j = 0; j < mp.ops[i].k; ++j) sup[n + i] |= sup[mp.ops[i].in[j]];
	std::vector<int> pos(n, -1), at;
	{
		std::vector<char> reached(G, 0);
		uint64_t placed = 0;
		for (int p = 0; p < no; ++p)
		{
			std::vector<int> more(n, 0);
			for (int i = 0; i < G; ++i)
				if (!reached[i])
					for (uint64_t x = sup[n + i] & ~placed; x; x &= x - 1) ++more[__builtin_ctzll(x)];
			int best = -1;
			for (int x = lanes; x < n; ++x)
				if (!(placed >> x & 1) && (best < 0 || more[x] < more[best])) best = x;
			pos[best] = p, placed |= 1ull << best, at.push_back(best);
			for (int i = 0; i < G; ++i)
				if (sup[n + i] >> best & 1) reached[i] = 1;
		}
	}
	for (int x = lanes; x < n; ++x) pm[x] = 1ull << pos[x];
	for (int i = 0; i < G; ++i)
		for (int j = 0; j < mp.ops[i].k; ++j) pm[n + i] |= pm[mp.ops[i].in[j]];
	// the level of an instruction: the lowest bit it depends on; L and above run once a chunk
	std::vector<std::vector<int>> by_level(L + 1);
	C.share = 0;
	for (int i = 0; i < G; ++i)
	{
		const int q = std::min(L, pm[n + i] ? __builtin_ctzll(pm[n + i]) : L);
		by_level[q].push_back(i);
		C.share += std::ldexp(1.0, -q);
	}
	C.share /= std::max(1, G);

	std::ostringstream o;
	auto v = [](int x) { return "%v" + std::to_string(x); };
	auto r = [](const char *s, int x) { return std::string(s) + std::to_string(x); };
	const int A = 0xF0, B = 0xCC, Cc = 0xAA; // lop3's table is f(a, b, c) on these patterns
	auto lop = [&](const std::string &d, const std::string &a, const std::string &b, const std::string &c, int f) {
		o << "\tlop3.b32 " << d << ", " << a << ", " << b << ", " << c << ", " << (f & 255) << ";\n";
	};
	auto gates = [&](const std::vector<int> &ops) {
		for (int i : ops)
		{
			const Op &op = mp.ops[i];
			if (op.k == 0)
			{
				o << "\tmov.b32 " << v(n + i) << ", " << (op.tt & 1 ? -1 : 0) << ";\n";
				continue;
			}
			// in[j] is bit j of the row of tt, and lop3 reads its first operand as bit 2. A missing
			// operand repeats in[0], and the table reads only the bits of the operands there are
			int f = 0;
			for (int row = 0; row < 8; ++row) f |= ((op.tt >> (row & ((1 << op.k) - 1))) & 1) << row;
			lop(v(n + i), v(op.in[op.k > 2 ? 2 : 0]), v(op.in[op.k > 1 ? 1 : 0]), v(op.in[0]), f);
		}
	};
	// The sums are added up in 32 bits, which hold 1024 words (one grows by at most 8 * 4 * 255^2
	// a word), and then into 64-bit totals in local memory: the registers are for the gates.
	std::vector<std::string> acc;
	for (int d = 0; d < D; ++d) acc.push_back(r("%s", d));
	for (int p = 0; p < P; ++p) acc.push_back(r("%q", p));
	auto flush = [&]() {
		for (size_t i = 0; i < acc.size(); ++i)
			o << "\tld.local.u64 %x, [tot+" << 8 * i << "];\n\tcvt.u64.u32 %z, " << acc[i] << ";\n\tadd.u64 %x, %x, %z;\n\tst.local.u64 [tot+" << 8 * i
			  << "], %x;\n\tmov.u32 " << acc[i] << ", 0;\n";
	};

	// sm_61 for dp4a; the driver compiles it for the GPU it runs on
	o << ".version 7.8\n.target sm_61\n.address_size 64\n"
	  << ".visible .entry sim(.param .u64 cbegin, .param .u64 cend, .param .u64 recs, .param .u64 best)\n.maxntid 256, 1, 1\n{\n"
	  << "\t.reg .b32 %v<" << n + G << ">, %e<" << K << ">, %a<" << 8 * D << ">, %s<" << D << ">, %q<" << P << ">;\n"
	  << "\t.reg .b32 %t, %y, %valid, %any, %eq, %above, %most, %carry, %j, %cnt, %lo, %hi, %wlo, %whi, %ones, %live, %lim;\n"
	  << "\t.reg .u32 %th, %blk, %nblk;\n";
	o << "\t.local .align 8 .b8 tot[" << 8 * acc.size() << "];\n"
	  << "\t.reg .u64 %c, %cend, %stride, %recs, %x, %z, %sum, %nz, %wce, %wcc, %best;\n\t.reg .pred %p, %lane0, %l<" << D << ">;\n"
	  << "\tld.param.u64 %c, [cbegin];\n\tld.param.u64 %cend, [cend];\n\tld.param.u64 %recs, [recs];\n\tld.param.u64 %best, [best];\n"
	  << "\tcvta.to.global.u64 %recs, %recs;\n\tcvta.to.global.u64 %best, %best;\n"
	  << "\tmov.u32 %blk, %ctaid.x;\n\tmov.u32 %th, %tid.x;\n\tmov.u32 %nblk, %nctaid.x;\n"
	  << "\tmul.wide.u32 %x, %blk, 256;\n\tcvt.u64.u32 %z, %th;\n\tadd.u64 %x, %x, %z;\n\tadd.u64 %c, %c, %x;\n"
	  << "\tmul.wide.u32 %stride, %nblk, 256;\n\tmov.u64 %nz, 0;\n\tmov.u64 %wcc, 0;\n";
	for (size_t i = 0; i < acc.size(); ++i) o << "\tmov.u32 " << acc[i] << ", 0;\n\tst.local.u64 [tot+" << 8 * i << "], 0;\n";
	o << "\tmov.b32 %wlo, 0;\n\tmov.b32 %whi, 0;\n\tmov.u32 %cnt, 0;\n\tmov.b32 %lim, 0;\n";
	o << "\tmov.b32 %ones, 0x01010101;\n";
	const char *pattern[5] = {"0xAAAAAAAA", "0xCCCCCCCC", "0xF0F0F0F0", "0xFF00FF00", "0xFFFF0000"};
	for (int i = 0; i < lanes; ++i) o << "\tmov.b32 " << v(i) << ", " << pattern[i] << ";\n";
	o << "\tmov.b32 %valid, " << (n >= 5 ? -1 : (int)((1ull << (1 << n)) - 1)) << ";\n";

	// lim: 2^ the digit of the top bit of the largest |e| (wlo, whi), held in x
	auto limit = [&]() {
		o << "\tclz.b64 %t, %x;\n\tsub.u32 %t, 63, %t;\n\tshr.u32 %t, %t, 3;\n\tmov.b32 %lim, 1;\n\tshl.b32 %lim, %lim, %t;\n";
	};
	// a chunk: its inputs and what depends on no other. And the largest |e| that a thread of the GPU
	// has met (best), if larger than this thread's, becomes its own, of no lanes yet: its lanes and
	// those above it are then counted here, and the others skip the comparison (below)
	o << "CHUNK:\n\tsetp.ge.u64 %p, %c, %cend;\n\t@%p bra FIN;\n"
	  << "\tld.volatile.global.u64 %x, [%best];\n\tmov.b64 %z, {%wlo, %whi};\n\tsetp.le.u64 %p, %x, %z;\n\t@%p bra OWN;\n"
	  << "\tmov.b64 {%wlo, %whi}, %x;\n\tmov.u64 %wcc, 0;\n";
	limit();
	o << "OWN:\n";
	for (int q = L; q < no; ++q)
		o << "\tshr.u64 %x, %c, " << q - L << ";\n\tcvt.u32.u64 %t, %x;\n\tand.b32 %t, %t, 1;\n\tneg.s32 " << v(at[q]) << ", %t;\n";
	gates(by_level[L]);
	o << "\tmov.u32 %j, 0;\nWORD:\n";
	// level q, and its input, where the low q bits of j are 0; the levels from the highest
	for (int q = L - 1; q >= 0; --q)
	{
		o << "\tand.b32 %t, %j, " << ((1u << q) - 1) << ";\n\tsetp.ne.u32 %p, %t, 0;\n\t@%p bra SKIP" << q << ";\n";
		o << "\tshr.u32 %t, %j, " << q << ";\n\tand.b32 %t, %t, 1;\n\tneg.s32 " << v(at[q]) << ", %t;\n";
		gates(by_level[q]);
		o << "SKIP" << q << ":\n";
	}

	// the error bits, and the lanes where e is not 0
	for (int k = 0; k < K; ++k)
	{
		const Output &out = mp.outs[k];
		if (out.val < 0) o << "\tmov.b32 %e" << k << ", " << (out.inv ? -1 : 0) << ";\n";
		else o << (out.inv ? "\tnot.b32 %e" : "\tmov.b32 %e") << k << ", " << v(out.val) << ";\n";
	}
	// (from the first error bit and not from 0: ptxas at level 1 and above crashes on a lop3 of a constant that decides a branch)
	o << "\tmov.b32 %any, %e0;\n";
	for (int k = 1; k < K; k += 2) lop("%any", "%any", r("%e", k), r("%e", k + 1 < K ? k + 1 : k), A | B | Cc);
	o << "\tand.b32 %any, %any, %valid;\n\tsetp.eq.b32 %p, %any, 0;\n\t@%p bra NEXT;\n";
	o << "\tpopc.b32 %t, %any;\n\tcvt.u64.u32 %x, %t;\n\tadd.u64 %nz, %nz, %x;\n";
	// |e| = (e ^ s) + s: x = e ^ s is 0 at the sign's position, whose bit of |e| is the carry
	o << "\tand.b32 %carry, %e" << K - 1 << ", %valid;\n";
	for (int k = 0; k < K; ++k)
	{
		lop("%t", r("%e", k), r("%e", K - 1), "%valid", (A ^ B) & Cc);
		o << "\txor.b32 %a" << k << ", %t, %carry;\n\tand.b32 %carry, %carry, %t;\n";
	}
	for (int k = K; k < 8 * D; ++k) o << "\tmov.b32 %a" << k << ", 0;\n"; // the transposes below leave them changed
	// The digits of eight bits of |e| that are not 0 in all the lanes of the word: l<d>, and bit d of live
	// (only the bits of |e|, not the zeros above them; and with or, as ptxas 13.3 at level 4 crashes on these
	// ors written as lop3, which it makes of them anyway)
	o << "\tmov.b32 %live, 0;\n";
	for (int d = 0; d < D; ++d)
	{
		o << "\tmov.b32 %t, %a" << 8 * d << ";\n";
		for (int k = 8 * d + 1; k < std::min(8 * d + 8, K); ++k) o << "\tor.b32 %t, %t, %a" << k << ";\n";
		o << "\tsetp.ne.b32 %l" << d << ", %t, 0;\n\tselp.b32 %t, " << (1 << d) << ", 0, %l" << d << ";\n\tor.b32 %live, %live, %t;\n";
	}
	// The largest |e|, against the largest so far (wlo, whi), from the top bit down: eq
	// are the lanes equal to it so far, above those with a 1 where it has a 0. Few
	// words have a lane above it, and those find the new largest and its lanes.
	// Most words have no lane with a digit as high as the top one of the largest, below which
	// all their lanes are, and skip it: lim is 2^ that digit, so then live < lim (lim is 0 at the start)
	auto whalf = [](int k) { return k < 32 ? "%wlo" : "%whi"; };
	o << "\tsetp.lt.u32 %p, %live, %lim;\n\t@%p bra DIGITS;\n";
	o << "\tmov.b32 %eq, %any;\n\tmov.b32 %above, 0;\n";
	for (int k = K - 1; k >= 0; --k)
	{
		o << "\tbfe.s32 %y, " << whalf(k) << ", " << k % 32 << ", 1;\n"; // its bit k, as all ones or all zeros
		lop("%t", "%eq", r("%a", k), "%y", A & B & ~Cc);
		o << "\tor.b32 %above, %above, %t;\n";
		lop("%eq", "%eq", r("%a", k), "%y", A & ~(B ^ Cc));
	}
	o << "\tsetp.ne.b32 %p, %above, 0;\n\t@%p bra ABOVE;\n\tpopc.b32 %t, %eq;\n\tcvt.u64.u32 %x, %t;\n\tadd.u64 %wcc, %wcc, %x;\n"
	  << "\tbra DIGITS;\nABOVE:\n\tmov.b32 %most, %any;\n\tmov.b32 %wlo, 0;\n\tmov.b32 %whi, 0;\n";
	for (int k = K - 1; k >= 0; --k)
		o << "\tand.b32 %t, %most, %a" << k << ";\n\tsetp.ne.b32 %p, %t, 0;\n\t@%p or.b32 " << whalf(k) << ", " << whalf(k) << ", " << (1u << (k % 32))
		  << ";\n\t@%p mov.b32 %most, %t;\n";
	o << "\tpopc.b32 %t, %most;\n\tcvt.u64.u32 %wcc, %t;\n\tmov.b64 %x, {%wlo, %whi};\n\tatom.global.max.u64 %z, [%best], %x;\n";
	limit();
	o << "DIGITS:\n";
	// the digits: a[8d + i] is bit 8d + i of |e|, and after the transpose byte c of it is digit d of lane 8c + i
	// A digit that is 0 in all the lanes of the word (the high digits, on most words of a multiplier)
	// is not transposed and adds nothing. Digit d is transposed, and then its sum and its products
	// with the digits f <= d that are not 0 are added
	const unsigned mask[3] = {0x0F0F0F0F, 0x33333333, 0x55555555};
	std::vector<std::vector<int>> pair(D, std::vector<int>(D));
	for (int d = 0, p = 0; d < D; ++d)
		for (int f = d; f < D; ++f, ++p) pair[d][f] = p;
	for (int d = 0; d < D; ++d)
	{
		o << "\t@!%l" << d << " bra DEAD" << d << ";\n";
		for (int s = 0, j = 4; j; j >>= 1, ++s)
			for (int k = 0; k < 8; ++k)
				if (!(k & j))
				{
					const std::string rk = r("%a", 8 * d + k), rj = r("%a", 8 * d + k + j);
					o << "\tshr.b32 %t, " << rk << ", " << j << ";\n\tmov.b32 %y, " << mask[s] << ";\n";
					lop("%t", "%t", rj, "%y", (A ^ B) & Cc);
					o << "\txor.b32 " << rj << ", " << rj << ", %t;\n\tshl.b32 %t, %t, " << j << ";\n\txor.b32 " << rk << ", " << rk << ", %t;\n";
				}
		for (int i = 0; i < 8; ++i) o << "\tdp4a.u32.u32 %s" << d << ", %a" << 8 * d + i << ", %ones, %s" << d << ";\n";
		for (int f = 0; f <= d; ++f)
		{
			const int p = pair[f][d];
			if (f < d) o << "\t@!%l" << f << " bra PAIR" << p << ";\n";
			for (int i = 0; i < 8; ++i) o << "\tdp4a.u32.u32 %q" << p << ", %a" << 8 * f + i << ", %a" << 8 * d + i << ", %q" << p << ";\n";
			if (f < d) o << "PAIR" << p << ":\n";
		}
		o << "DEAD" << d << ":\n";
	}
	// cnt counts the words across the chunks, for the flushes
	o << "NEXT:\n\tadd.u32 %j, %j, 1;\n\tadd.u32 %cnt, %cnt, 1;\n\tand.b32 %t, %cnt, 1023;\n\tsetp.ne.u32 %p, %t, 0;\n\t@%p bra NOFLUSH;\n";
	flush();
	o << "NOFLUSH:\n\tsetp.lt.u32 %p, %j, " << (1u << L) << ";\n\t@%p bra WORD;\n"
	  << "\tadd.u64 %c, %c, %stride;\n\tbra CHUNK;\nFIN:\n";
	flush();

	// each warp's sums by shuffles, one at a time, and lane 0 writes them
	o << "\tmov.b64 %wce, {%wlo, %whi};\n\tand.b32 %t, %th, 31;\n\tsetp.eq.u32 %lane0, %t, 0;\n"
	  << "\tmul.wide.u32 %x, %blk, 256;\n\tcvt.u64.u32 %z, %th;\n\tadd.u64 %x, %x, %z;\n\tshr.u64 %x, %x, 5;\n"
	  << "\tmul.lo.u64 %x, %x, " << 8 * C.record << ";\n\tadd.u64 %recs, %x, %recs;\n";
	auto shfl = [&](const std::string &x, int off) {
		o << "\tmov.b64 {%lo, %hi}, " << x << ";\n\tshfl.sync.down.b32 %lo, %lo, " << off << ", 31, -1;\n\tshfl.sync.down.b32 %hi, %hi, " << off
		  << ", 31, -1;\n\tmov.b64 %z, {%lo, %hi};\n";
	};
	for (size_t i = 0; i <= acc.size(); ++i)
	{
		if (i) o << "\tld.local.u64 %sum, [tot+" << 8 * (i - 1) << "];\n";
		else o << "\tmov.u64 %sum, %nz;\n";
		for (int off = 16; off; off >>= 1) shfl("%sum", off), o << "\tadd.u64 %sum, %sum, %z;\n";
		o << "\t@%lane0 st.global.u64 [%recs+" << 8 * (i ? i + 2 : 0) << "], %sum;\n";
	}
	for (int off = 16; off; off >>= 1)
	{
		// the other's largest |e| and its count: an equal one adds, a larger one replaces
		shfl("%wce", off);
		o << "\tmov.u64 %x, %z;\n";
		shfl("%wcc", off);
		o << "\tsetp.eq.u64 %p, %x, %wce;\n\t@%p add.u64 %wcc, %wcc, %z;\n\tsetp.gt.u64 %p, %x, %wce;\n\t@%p mov.u64 %wce, %x;\n\t@%p mov.u64 %wcc, %z;\n";
	}
	o << "\t@%lane0 st.global.u64 [%recs+8], %wce;\n\t@%lane0 st.global.u64 [%recs+16], %wcc;\n\tret;\n}\n";
	C.ptx = o.str();
	return C;
}

// The calls of the CUDA driver that sim makes, from libcuda at run time
struct Cuda
{
	typedef int R;
	typedef unsigned long long Ptr;
	void *lib = nullptr;
	R (*cuInit)(unsigned);
	R (*cuDeviceGetCount)(int *);
	R (*cuDeviceGet)(int *, int);
	R (*cuDeviceGetAttribute)(int *, int, int);
	R (*cuDeviceGetName)(char *, int, int);
	R (*cuDevicePrimaryCtxRetain)(void **, int);
	R (*cuCtxSetCurrent)(void *);
	R (*cuCtxSynchronize)();
	R (*cuLinkCreate)(unsigned, int *, void **, void **);
	R (*cuLinkAddData)(void *, int, void *, size_t, const char *, unsigned, int *, void **);
	R (*cuLinkComplete)(void *, void **, size_t *);
	R (*cuLinkDestroy)(void *);
	R (*cuModuleLoadData)(void **, const void *);
	R (*cuModuleGetFunction)(void **, void *, const char *);
	R (*cuMemAlloc)(Ptr *, size_t);
	R (*cuMemFree)(Ptr);
	R (*cuMemcpyDtoH)(void *, Ptr, size_t);
	R (*cuMemcpyHtoD)(Ptr, const void *, size_t);
	R (*cuLaunchKernel)(void *, unsigned, unsigned, unsigned, unsigned, unsigned, unsigned, unsigned, void *, void **, void **);
	template <class F> bool get(F &f, const char *name) { return (f = (F)dlsym(lib, name)) != nullptr; }
	bool open()
	{
		if (!(lib = dlopen("libcuda.so.1", RTLD_NOW))) return false;
		return get(cuInit, "cuInit") && get(cuDeviceGetCount, "cuDeviceGetCount") && get(cuDeviceGet, "cuDeviceGet") &&
			   get(cuDeviceGetAttribute, "cuDeviceGetAttribute") && get(cuDeviceGetName, "cuDeviceGetName") &&
			   get(cuDevicePrimaryCtxRetain, "cuDevicePrimaryCtxRetain") && get(cuCtxSetCurrent, "cuCtxSetCurrent") &&
			   get(cuCtxSynchronize, "cuCtxSynchronize") && get(cuLinkCreate, "cuLinkCreate_v2") && get(cuLinkAddData, "cuLinkAddData_v2") &&
			   get(cuLinkComplete, "cuLinkComplete") && get(cuLinkDestroy, "cuLinkDestroy") && get(cuModuleLoadData, "cuModuleLoadData") &&
			   get(cuModuleGetFunction, "cuModuleGetFunction") && get(cuMemAlloc, "cuMemAlloc_v2") && get(cuMemFree, "cuMemFree_v2") &&
			   get(cuMemcpyDtoH, "cuMemcpyDtoH_v2") && get(cuMemcpyHtoD, "cuMemcpyHtoD_v2") && get(cuLaunchKernel, "cuLaunchKernel") && !cuInit(0);
	}
};

// What the GPUs count, as the CPU's threads do
struct GpuTotals
{
	uint64_t nonzero = 0, wce = 0, wce_count = 0;
	std::vector<Big> dsum, dprod;
	bool operator==(const GpuTotals &t) const
	{
		if (nonzero != t.nonzero || wce != t.wce || wce_count != t.wce_count || dsum.size() != t.dsum.size()) return false;
		for (size_t i = 0; i < dsum.size(); ++i)
			if (dsum[i].str() != t.dsum[i].str()) return false;
		for (size_t i = 0; i < dprod.size(); ++i)
			if (dprod[i].str() != t.dprod[i].str()) return false;
		return true;
	}
};

// The PTX compiled at an optimisation level on GPU 0 of cu, as a cubin, or "" with the reason in err
static std::string gpu_compile(Cuda &cu, const std::string &ptx, int level, std::string &err)
{
	char log[8192] = "";
	int keys[3] = {7 /* CU_JIT_OPTIMIZATION_LEVEL */, 5 /* CU_JIT_ERROR_LOG_BUFFER */, 6 /* its size */};
	void *vals[3] = {(void *)(size_t)level, log, (void *)(size_t)sizeof log};
	void *ctx = nullptr, *link = nullptr, *cubin = nullptr;
	size_t size = 0;
	int dev = 0;
	if (cu.cuDeviceGet(&dev, 0) || cu.cuDevicePrimaryCtxRetain(&ctx, dev) || cu.cuCtxSetCurrent(ctx) || cu.cuLinkCreate(3, keys, vals, &link))
		return err = "no GPU", "";
	if (cu.cuLinkAddData(link, 1 /* CU_JIT_INPUT_PTX */, (void *)ptx.c_str(), ptx.size() + 1, "sim", 0, nullptr, nullptr) ||
		cu.cuLinkComplete(link, &cubin, &size))
		return err = std::string("the PTX does not compile: ") + log, "";
	std::string image((const char *)cubin, size);
	cu.cuLinkDestroy(link);
	return image;
}

// The kernel on up to ngpu GPUs, the chunks split evenly between them, in
// batches. ptxas has been seen to miscompile lop3 at optimisation levels above
// 0, and to crash (circuit_sim's bench/ptxas_bug, driver 610.57 and CUDA
// 13.3); and on a large circuit it takes long, longer than the run. So the
// kernel compiled at level 0 starts the run, while a child process compiles
// it at level opt (a crash kills only the child). When that one is ready it
// is compared with level 0 on a sample of chunks (unless SIM_GPU_CHECK=0),
// and runs the batches that are left. The child starts before this process
// opens the driver, which does not survive a fork.
static void gpu_run(const GpuCode &C, int ngpu, int opt, uint64_t chunks, GpuTotals &T, double &compile, double &kernel, int &used,
					std::string &name, std::string &levels)
{
	auto secs = [](auto from) { return std::chrono::duration<double>(std::chrono::steady_clock::now() - from).count(); };
	const auto t0 = std::chrono::steady_clock::now();
	int fd[2] = {-1, -1};
	pid_t child = -1;
	if (opt > 0 && !pipe(fd) && (child = fork()) == 0)
	{
		close(fd[0]);
		Cuda cu;
		std::string err, image = cu.open() ? gpu_compile(cu, C.ptx, opt, err) : "";
		for (size_t at = 0; at < image.size();)
		{
			const ssize_t k = write(fd[1], image.data() + at, image.size() - at);
			if (k <= 0) _exit(1);
			at += k;
		}
		_exit(image.empty());
	}
	if (fd[1] >= 0) close(fd[1]);
	if (opt > 0 && child < 0) opt = 0;
	Cuda cu;
	int have = 0;
	if (!cu.open() || cu.cuDeviceGetCount(&have) || have < 1) die("SIM_GPU: no CUDA driver (libcuda.so.1) or no GPU");
	ngpu = used = std::min(ngpu, have);
	{
		char s[256] = "";
		int dev = 0;
		cu.cuDeviceGet(&dev, 0), cu.cuDeviceGetName(s, sizeof s, dev), name = s;
	}
	std::string err, image0 = gpu_compile(cu, C.ptx, 0, err);
	if (image0.empty()) die("SIM_GPU: " + err);
	std::vector<void *> ctx(ngpu);
	for (int g = 0; g < ngpu; ++g)
	{
		int dev = 0;
		if (cu.cuDeviceGet(&dev, g) || cu.cuDevicePrimaryCtxRetain(&ctx[g], dev)) die("SIM_GPU: cannot open GPU " + std::to_string(g));
	}
	auto build = [&](const std::string &image) {
		std::vector<void *> fn(ngpu);
		for (int g = 0; g < ngpu; ++g)
		{
			void *mod = nullptr;
			cu.cuCtxSetCurrent(ctx[g]);
			if (cu.cuModuleLoadData(&mod, image.data()) || cu.cuModuleGetFunction(&fn[g], mod, "sim")) die("SIM_GPU: the kernel does not load");
		}
		return fn;
	};
	const std::vector<void *> safe = build(image0);
	compile = secs(t0);

	// chunks [b, e) on each GPU, its records summed into out
	const unsigned threads = 256;
	std::vector<Cuda::Ptr> recs(ngpu, 0), best(ngpu, 0);
	std::vector<size_t> held(ngpu, 0);
	const int D = C.digits, P = D * (D + 1) / 2;
	auto launch = [&](const std::vector<void *> &fn, int gpus, uint64_t begin, uint64_t end, GpuTotals &out) {
		std::vector<unsigned> grid(gpus);
		for (int g = 0; g < gpus; ++g)
		{
			uint64_t b = begin + (end - begin) * g / gpus, e = begin + (end - begin) * (g + 1) / gpus;
			grid[g] = (unsigned)std::max<uint64_t>(1, std::min<uint64_t>((e - b + threads - 1) / threads, 4096));
			const size_t bytes = (size_t)grid[g] * threads / 32 * C.record * 8;
			cu.cuCtxSetCurrent(ctx[g]);
			if (held[g] < bytes)
			{
				if (recs[g]) cu.cuMemFree(recs[g]);
				if (cu.cuMemAlloc(&recs[g], bytes)) die("SIM_GPU: out of GPU memory");
				held[g] = bytes;
			}
			// best starts at the largest |e| of out: met in its assignments, and counted there
			if (!best[g] && cu.cuMemAlloc(&best[g], 8)) die("SIM_GPU: out of GPU memory");
			cu.cuMemcpyHtoD(best[g], &out.wce, 8);
			void *args[4] = {&b, &e, &recs[g], &best[g]};
			if (cu.cuLaunchKernel(fn[g], grid[g], 1, 1, threads, 1, 1, 0, nullptr, args, nullptr)) die("SIM_GPU: the kernel does not start");
		}
		if (out.dsum.empty()) out.dsum.assign(D, Big()), out.dprod.assign(P, Big());
		std::vector<u128> sums(D + P, 0); // of the records, in 128 bits: no record has more than 64
		for (int g = 0; g < gpus; ++g)
		{
			cu.cuCtxSetCurrent(ctx[g]);
			if (cu.cuCtxSynchronize()) die("SIM_GPU: the kernel failed");
			std::vector<uint64_t> h((size_t)grid[g] * threads / 32 * C.record);
			cu.cuMemcpyDtoH(h.data(), recs[g], h.size() * 8);
			for (size_t w = 0; w < h.size(); w += C.record)
			{
				const uint64_t *x = &h[w];
				out.nonzero += x[0];
				if (x[1] > out.wce) out.wce = x[1], out.wce_count = 0;
				if (x[1] == out.wce) out.wce_count += x[2];
				for (int i = 0; i < D + P; ++i) sums[i] += x[3 + i];
			}
		}
		for (int i = 0; i < D + P; ++i)
		{
			Big &to = i < D ? out.dsum[i] : out.dprod[i - D];
			to.add((uint64_t)sums[i], 0), to.add((uint64_t)(sums[i] >> 64), 64);
		}
	};
	// The child's kernel, loaded and checked: fast is then its functions, or empty if it failed
	std::vector<void *> fast;
	std::string got;
	auto adopt = [&]() {
		char buf[65536];
		for (ssize_t k; (k = read(fd[0], buf, sizeof buf)) > 0;) got.append(buf, k);
		close(fd[0]);
		int status = 0;
		waitpid(child, &status, 0);
		child = -1;
		if (WIFEXITED(status) && !WEXITSTATUS(status) && !got.empty()) fast = build(got);
		else if (WIFSIGNALED(status)) fprintf(stderr, "SIM_GPU: ptxas crashed at level %d (signal %d), so level 0 runs\n", opt, WTERMSIG(status));
		else fprintf(stderr, "SIM_GPU: the kernel did not compile at level %d, so level 0 runs\n", opt);
		const char *ck = std::getenv("SIM_GPU_CHECK");
		if (fast.empty() || (ck && !std::atoi(ck))) return;
		GpuTotals a, b;
		const uint64_t sample = std::min<uint64_t>(chunks, std::max(1, (1 << 16) >> C.loop)); // 2^21 assignments, or one chunk
		launch(fast, 1, 0, sample, a), launch(safe, 1, 0, sample, b);
		if (!(a == b))
			fprintf(stderr, "SIM_GPU: the kernel compiled at level %d disagrees with level 0 on a sample: ptxas miscompiled it, so level 0 runs\n", opt),
				fast.clear();
	};
	// whether the child is done (adopting its kernel if it has just finished); the time of that counts as setup
	double checking = 0;
	auto ready = [&](bool wait) {
		if (child <= 0) return true;
		pollfd pf = {fd[0], POLLIN, 0};
		if (!wait && poll(&pf, 1, 0) <= 0) return false;
		const auto from = std::chrono::steady_clock::now();
		adopt();
		checking += secs(from);
		return true;
	};
	// SIM_GPU_WAIT=1: wait for the child and run all at its level, as before (for measurements)
	const bool wait = std::getenv("SIM_GPU_WAIT") && std::atoi(std::getenv("SIM_GPU_WAIT"));
	if (wait) ready(true), compile = secs(t0), checking = 0;
	{
		GpuTotals warm; // the first launch loads the module
		launch(fast.empty() ? safe : fast, ngpu, 0, std::min<uint64_t>(chunks, ngpu), warm);
	}
	// While the child compiles, batches of about a 64th of the run (but no fewer chunks than fill
	// the GPUs) at level 0; then the rest in one launch, at the level that is best by then
	const uint64_t batch = std::max<uint64_t>(chunks / 64, (uint64_t)ngpu * 4096 * threads);
	const auto t1 = std::chrono::steady_clock::now();
	uint64_t switched = chunks;
	for (uint64_t b = 0; b < chunks;)
	{
		const bool done = ready(false);
		if (done && !fast.empty()) switched = b;
		const uint64_t e = done ? chunks : std::min(chunks, b + batch);
		launch(switched <= b ? fast : safe, ngpu, b, e, T);
		b = e;
	}
	kernel = secs(t1) - checking, compile += checking;
	if (child > 0) kill(child, SIGKILL), waitpid(child, nullptr, 0), close(fd[0]);
	char note[160];
	if (opt == 0) snprintf(note, sizeof note, "level 0");
	else if (switched == 0) snprintf(note, sizeof note, "level %d", opt);
	else if (switched < chunks) snprintf(note, sizeof note, "level 0 for %.0f%% of it, then level %d", 100.0 * switched / chunks, opt);
	else snprintf(note, sizeof note, "level 0 (level %d %s)", opt, fast.empty() && got.empty() ? "not ready in time" : "not used");
	levels = note;
	for (int g = 0; g < ngpu; ++g)
		if (recs[g]) cu.cuCtxSetCurrent(ctx[g]), cu.cuMemFree(recs[g]), cu.cuMemFree(best[g]);
}

int main(int argc, char **argv)
{
	std::vector<const char *> files;
	const char *listing = nullptr;
	for (int i = 1; i < argc; ++i)
		if (!std::strcmp(argv[i], "--asm") && i + 1 < argc) listing = argv[++i];
		else files.push_back(argv[i]);
	if (files.empty() || files.size() > 2 || files[0][0] == '-')
	{
		std::cerr << "usage: sim [--asm <out.s>] <miter.cnf>\n       sim [--asm <out.s>] <miter.v> <gates.genlib>\n"
					 "--asm also writes the code as an assembly file, each instruction with the gates of the file it stands for\n";
		return 1;
	}
	if (listing && !(asm_out = fopen(listing, "w"))) die(std::string("cannot write ") + listing);
	const auto t0 = std::chrono::steady_clock::now();
	auto secs = [](auto from) { return std::chrono::duration<double>(std::chrono::steady_clock::now() - from).count(); };
	const Miter m = read(files);
	// SIM_GPU: the cover of AVX-512, three inputs an instruction
	const char *gpu_env = std::getenv("SIM_GPU");
	const int gpus = gpu_env ? std::atoi(gpu_env) : 0;
	if (gpus > 0 && asm_out) die("--asm writes the code of the CPU: not with SIM_GPU");
	const Target tg = gpus > 0 ? Target{"GPU", 32, 8, 3, {TERN}} : target();
	Mapped mp = map(m, tg);
	if (asm_out)
	{
		const char *const c = remark;
		fprintf(asm_out, "%s %s as %s instructions: the code that sim writes into memory and runs.\n%s\n", c, files[0], tg.name, c);
		fprintf(asm_out, "%s After each instruction come its bytes, what it computes, and the gates of the\n", c);
		fprintf(asm_out, "%s file that it stands for, as %s:<lines> <gate>. In what it computes,\n", c, m.file.c_str());
		fprintf(asm_out, files.size() == 2 ? "%s   a name     is the net of that name in the netlist,\n" : "%s   x<k>       is variable k of the CNF,\n", c);
		fprintf(asm_out, "%s   v<i>       is a value that no signal of the file names (the result of instruction i),\n", c);
		fprintf(asm_out, "%s   ~ & | ^    are not, and, or and xor; s ? a : b is a where s is 1 and b where it is 0;\n", c);
		fprintf(asm_out, "%s   maj        is the majority of three.\n", c);
		fprintf(asm_out, "%s One instruction may stand for several gates, and one gate may take several\n", c);
		fprintf(asm_out, "%s instructions. Where two gates have a part in common, it is counted with the first.\n%s\n", c, c);
#if defined(__x86_64__)
		fprintf(asm_out, "%s The operands are in the order of the GNU assembler, the destination last.\n", c);
		fprintf(asm_out, "%s   vpandn a, b, d             d = ~b & a\n", c);
		fprintf(asm_out, "%s   vpternlogq $t, c, b, a     a = bit 4a + 2b + c of t, for each bit of the register\n", c);
		fprintf(asm_out, "%s   {disp8}                    the offset 0 as one byte, which is how sim writes it\n%s\n", c, c);
#else
		fprintf(asm_out, "%s The destination is the first operand.\n", c);
		fprintf(asm_out, "%s   bic d, n, m       d = n & ~m            orn d, n, m       d = n | ~m\n", c);
		fprintf(asm_out, "%s   bsl d, n, m       d = d ? n : m         eor3 d, n, m, a   d = n ^ m ^ a\n", c);
		fprintf(asm_out, "%s   bit d, n, m       d = m ? n : d         bcax d, n, m, a   d = n ^ (m & ~a)\n", c);
		fprintf(asm_out, "%s   bif d, n, m       d = m ? d : n\n%s\n", c, c);
		if (tg.kinds.size() > 6) fprintf(asm_out, "\t.arch armv8.2-a+sha3\n");
#endif
	}
	// inputs the error bits do not depend on are not enumerated: each doubles every count
	const int n = mp.n, free_inputs = m.n_inputs - n, K = m.e.size();
	const int W = tg.words, lane_bits = 6 + __builtin_ctz(W);
	printf("inputs %d (%d enumerated), error bits %d, ANDs %d\n", m.n_inputs, n, K, mp.ands);
	// (the counts are 64-bit: a sum of 2^48 products of two digits of seven bits, or of eight on the GPU, still fits)
	if (n > 48) die(std::to_string(n) + " inputs to enumerate: at most 48");
	if (gpus > 0)
	{
		if (K > 64) die("SIM_GPU: at most 64 error bits");
		const char *loop_env = std::getenv("SIM_GPU_LOOP"), *opt_env = std::getenv("SIM_GPU_OPT");
		const GpuCode C = gpu_code(mp, loop_env ? std::atoi(loop_env) : -1);
		if (const char *keep = std::getenv("SIM_GPU_PTX")) std::ofstream(keep) << C.ptx;
		const uint64_t chunks = 1ull << (std::max(0, n - 5) - C.loop);
		GpuTotals T;
		double compile = 0, kernel = 0;
		int used = 0;
		std::string name, levels;
		gpu_run(C, gpus, opt_env ? std::atoi(opt_env) : 4, chunks, T, compile, kernel, used, name, levels);
		printf("GPU: %d x %s: %zu lop3 for the gates, 32 assignments a word, %d words a thread; %.0f%% of the instructions a word by the schedule\n",
			   used, name.c_str(), mp.ops.size(), 1 << C.loop, 100 * C.share);
		printf("setup %.3f s, of it compiling %.3f s; simulated in %.4f s, the kernel compiled at %s\n", secs(t0) - kernel, compile, kernel,
			   levels.c_str());
		Big sum_abs, sum_sq, worst, errors, at_worst;
		for (int d = 0, p = 0; d < C.digits; ++d)
		{
			sum_abs = sum_abs.plus(T.dsum[d].shl(8 * d));
			for (int f = d; f < C.digits; ++f, ++p) sum_sq = sum_sq.plus(T.dprod[p].shl(8 * (d + f) + (d != f)));
		}
		worst.add(T.wce, 0), errors.add(T.nonzero, 0), at_worst.add(T.wce_count, 0);
		const double total = std::ldexp(1.0, n);
		printf("wce %s  pwce %.10g  pe %.10g  mae %.10g  mse %.10g\n", worst.str().c_str(), T.wce_count / total, T.nonzero / total,
			   sum_abs.value() / total, sum_sq.value() / total);
		printf("counts: nonzero %s  sum_abs %s  sum_sq %s  wce_count %s\n", errors.shl(free_inputs).str().c_str(),
			   sum_abs.shl(free_inputs).str().c_str(), sum_sq.shl(free_inputs).str().c_str(), at_worst.shl(free_inputs).str().c_str());
		return 0;
	}
	int threads = 1;
	if (const char *s = std::getenv("SIM_THREADS")) threads = std::max(1, std::atoi(s));
	// a table is filled in the order of the blocks, which only one thread keeps
	double table_mb = threads > 1 ? 0 : 1024;
	if (const char *s = std::getenv("SIM_CACHE_MB"))
		if (threads == 1) table_mb = std::atof(s);
	const char *on = std::getenv("SIM_CACHE");
	const bool cache = !on || std::atoi(on);
	// the inputs inside a register: a trial where the run is long enough to pay for it, or SIM_INSIDE
	if (n > lane_bits)
	{
		const int last = n - lane_bits; // a run may start at input 0 .. last
		const char *given = std::getenv("SIM_INSIDE");
		const int want = given ? std::atoi(given) : -1;
		const bool trial = want < 0 && (given || (1ull << last) >= (uint64_t)threads * (last + 1) * SAMPLE * 256);
		double cost = 1;
		const int first = trial ? inside_trial(mp, tg, K, cost) : std::max(0, std::min(want, last));
		if (first) inputs_first(mp, first, lane_bits);
		if (!trial && given) printf("inside a register: inputs %d to %d (SIM_INSIDE)\n", mp.in[0], mp.in[lane_bits - 1]);
		else if (trial && first)
			printf("inside a register: inputs %d to %d, the cheapest of %d choices in a trial of %d blocks each (the first %d inputs: %.2f times the cost)\n",
				   mp.in[0], mp.in[lane_bits - 1], last + 1, (int)SAMPLE, lane_bits, cost);
		else if (trial)
			printf("inside a register: the first %d inputs, which a trial of %d choices on %d blocks each leaves in place\n", lane_bits, last + 1, (int)SAMPLE);
	}
	Jit jit(tg);
	const char *show = std::getenv("SIM_CACHE_SCHEDULE");
	const Schedule P = schedule(mp, tg, jit, cache, table_mb * 1048576.0, show ? std::atoi(show) : 0);
	if (asm_out) fclose(asm_out), asm_out = nullptr;
	const int no = P.no;
	printf("%s: %zu instructions for the gates, %zu loads, stores and copies, %zu bytes of code, %d assignments at a time\n", tg.name, jit.gates,
		   jit.moves, jit.code.size(), 64 * W);
	if (!no) printf("one block holds every assignment: each instruction runs once; setup %.3f s\n", secs(t0));
	else if (!cache) printf("cache off (SIM_CACHE=0): every instruction runs on every block; setup %.3f s\n", secs(t0));
	else
		printf("%zu groups, %d of them with tables (%.1f MB); %.0f%% of the instructions a block by the schedule; setup %.3f s\n", P.groups.size(),
			   P.tables, P.table_bytes / 1048576.0, 100 * P.share, secs(t0));
	for (const std::string &s : P.notes) puts(s.c_str());

	// fewer assignments than a register holds: the rest are not counted
	uint64_t valid[8];
	for (int w = 0; w < W; ++w)
	{
		const uint64_t first = 64ull * w, end = n < lane_bits ? 1ull << n : 64ull * W;
		valid[w] = end <= first ? 0 : end - first >= 64 ? ~0ull : (1ull << (end - first)) - 1;
	}
	const uint64_t blocks = 1ull << no;
	threads = (int)std::min<uint64_t>(threads, blocks);

	// What one thread counts over its blocks. |e| bit-sliced: e is two's
	// complement with the sign s at K - 1, and |e| = (e ^ s) + s. Bit k of |e|
	// over the assignments is a[k]. The metrics need the ones of each a[k]
	// (the sum of |e|) and of each pair a[i] & a[j] (the sum of e^2), and the
	// largest |e| with its assignments. Each thread writes its own totals in
	// every block, so no two of them may lie in one cache line.
	struct alignas(64) Totals
	{
		std::vector<uint64_t> pair_ones, wce, dsum, dprod; // dsum and dprod: the sums of DigitSums, when it is used in place of pair_ones
		uint64_t nonzero = 0, wce_count = 0;
		double t_gates = 0, t_all = 0;
	};
	// SIM_PAIRS=1 keeps the counts of pairs below on a processor that can do the digits
	int digits = 0; // the words of the register whose digits are used, or 0 for the pairs
#if defined(__x86_64__)
	const char *const sp = std::getenv("SIM_PAIRS");
	const int pair_mode = sp ? std::atoi(sp) : -1; // with the digits: 0 never counts pairs in their place, 2 always
	if (__builtin_cpu_supports("gfni") && pair_mode != 1)
	{
		if (W == 4 && __builtin_cpu_supports("avx2")) digits = 4;
		if (W == 8 && __builtin_cpu_supports("avx512bw")) digits = 8;
	}
#endif
	// the blocks first to last - 1, on values that belong to the calling thread; the code is shared
	auto run = [&](uint64_t first, uint64_t last, Totals &T) {
		uint64_t *V = (uint64_t *)std::aligned_alloc(64, (size_t)P.slots * 64);
		std::memset(V, 0, (size_t)P.slots * 64);
		// the inputs inside a register: within a word for the first six, across
		// the words of the register for the others
		for (size_t i = 0; i < P.inside.size(); ++i)
			for (int w = 0; w < W; ++w) V[P.inside[i] * W + w] = i < 6 ? X[i] : ((w >> (i - 6)) & 1 ? ~0ull : 0);
		std::vector<const uint64_t *> E(K);
		for (int k = 0; k < K; ++k) E[k] = V + (size_t)P.eslot[k] * W;
		std::vector<uint64_t> a((size_t)K * W), big(K / 64 + 1);
		std::vector<int> live;
		T.pair_ones.assign((size_t)K * K, 0), T.wce.assign(K / 64 + 1, 0);
#if defined(__x86_64__)
		DigitSums *ds = digits == 4 ? new DigitSums(K, P.ezero, pair_mode) : nullptr;
		DigitSums8 *ds8 = digits == 8 ? new DigitSums8(K, P.ezero, pair_mode) : nullptr;
#endif
		for (uint64_t blk = first; blk < last; ++blk)
		{
			// the bits of the block number that changed: 0 to top. The first
			// block of a thread sets every input and runs every group
			const int top = blk == first ? no : __builtin_ctzll(blk);
			for (int q = 0; q <= top && q < no; ++q)
				for (int w = 0; w < W; ++w) V[P.at[q] * W + w] = (blk >> q) & 1 ? ~0ull : 0;
			const bool timed = (blk * 0x9E3779B97F4A7C15ull) >> 56 == 0; // the clock is read on one block in 256, whichever bits changed
			std::chrono::steady_clock::time_point ta, tb;
			if (timed) ta = std::chrono::steady_clock::now();
			for (int gi : P.steps[top])
			{
				const Group &g = P.groups[gi];
				if (!g.table)
				{
					g.code(V);
					continue;
				}
				// a table belongs to a run of one thread, which meets the blocks in order
				const size_t bytes = (size_t)g.width * W * 8;
				uint64_t *out = V + (size_t)g.slot * W, *kept = g.table + gather(blk, g.mask) * g.width * W;
				if (blk & ~g.mask) std::memcpy(out, kept, bytes); // these bits had this value before
				else g.code(V), std::memcpy(kept, out, bytes);
			}
			if (timed) tb = std::chrono::steady_clock::now();

#if defined(__x86_64__)
			if (ds) ds->block(E.data(), valid, T.nonzero, T.wce, T.wce_count, big);
			else if (ds8) ds8->block(E.data(), valid, T.nonzero, T.wce, T.wce_count, big);
			else
#endif
			{
				uint64_t any[8] = {}, some = 0;
				for (int k = 0; k < K; ++k)
					for (int w = 0; w < W; ++w) any[w] |= E[k][w];
				for (int w = 0; w < W; ++w) any[w] &= valid[w], some |= any[w], T.nonzero += __builtin_popcountll(any[w]);
				if (some)
				{
					// x = e ^ s is 0 at the sign's position, whose bit of |e| is the carry
					uint64_t carry[8];
					const uint64_t *sg = E[K - 1];
					for (int w = 0; w < W; ++w) carry[w] = sg[w] & valid[w];
					live.clear();
					for (int k = 0; k < K; ++k)
					{
						uint64_t nz = 0;
						for (int w = 0; w < W; ++w)
						{
							const uint64_t x = (E[k][w] ^ sg[w]) & valid[w];
							nz |= a[k * W + w] = x ^ carry[w];
							carry[w] &= x;
						}
						if (nz) live.push_back(k);
					}
					for (size_t i = 0; i < live.size(); ++i)
						for (size_t j = i; j < live.size(); ++j)
						{
							uint64_t c = 0;
							for (int w = 0; w < W; ++w) c += __builtin_popcountll(a[live[i] * W + w] & a[live[j] * W + w]);
							T.pair_ones[live[i] * K + live[j]] += c;
						}
					// the largest |e| of the block, from its top bit down, and the assignments that have it
					uint64_t most[8];
					std::copy(any, any + W, most);
					std::fill(big.begin(), big.end(), 0);
					for (size_t i = live.size(); i-- > 0;)
					{
						uint64_t t[8], nz = 0;
						for (int w = 0; w < W; ++w) nz |= t[w] = most[w] & a[live[i] * W + w];
						if (nz) std::copy(t, t + W, most), big[live[i] / 64] |= 1ull << (live[i] % 64);
					}
					const bool more = std::lexicographical_compare(T.wce.rbegin(), T.wce.rend(), big.rbegin(), big.rend());
					if (more) T.wce = big, T.wce_count = 0;
					if (T.wce == big)
						for (int w = 0; w < W; ++w) T.wce_count += __builtin_popcountll(most[w]);
				}
			}
			if (timed)
			{
				T.t_gates += std::chrono::duration<double>(tb - ta).count();
				T.t_all += secs(ta);
			}
		}
#if defined(__x86_64__)
		if (ds) ds->finish(), T.dsum = ds->sum, T.dprod = ds->prod, ds->pairs_into(T.pair_ones);
		if (ds8) ds8->finish(), T.dsum = ds8->sum, T.dprod = ds8->prod, ds8->pairs_into(T.pair_ones);
		delete ds, delete ds8;
#endif
		std::free(V);
	};

	// thread k of t takes the blocks from blocks * k / t up to blocks * (k + 1) / t
	std::vector<Totals> totals(threads);
	const auto t1 = std::chrono::steady_clock::now();
	{
		std::vector<std::thread> pool;
		for (int k = 1; k < threads; ++k) pool.emplace_back(run, blocks * k / threads, blocks * (k + 1) / threads, std::ref(totals[k]));
		run(0, blocks / threads, totals[0]);
		for (std::thread &th : pool) th.join();
	}
	// the totals together: the counts add up, and the largest |e| keeps the count of the threads that reached it
	std::vector<uint64_t> pair_ones((size_t)K * K, 0), wce(K / 64 + 1, 0), dsum, dprod;
	uint64_t nonzero = 0, wce_count = 0;
	double t_gates = 0, t_all = 0;
	for (const Totals &T : totals)
	{
		nonzero += T.nonzero, t_gates += T.t_gates, t_all += T.t_all;
		for (size_t i = 0; i < pair_ones.size(); ++i) pair_ones[i] += T.pair_ones[i];
		if (dsum.size() < T.dsum.size()) dsum.resize(T.dsum.size(), 0), dprod.resize(T.dprod.size(), 0);
		for (size_t i = 0; i < T.dsum.size(); ++i) dsum[i] += T.dsum[i];
		for (size_t i = 0; i < T.dprod.size(); ++i) dprod[i] += T.dprod[i];
		if (std::lexicographical_compare(wce.rbegin(), wce.rend(), T.wce.rbegin(), T.wce.rend())) wce = T.wce, wce_count = 0;
		if (wce == T.wce) wce_count += T.wce_count;
	}
	if (threads > 1) printf("simulated in %.3f s on %d threads, %.0f%% of it in the gates\n", secs(t1), threads, t_all > 0 ? 100 * t_gates / t_all : 0.0);
	else printf("simulated in %.3f s, %.0f%% of it in the gates\n", secs(t1), t_all > 0 ? 100 * t_gates / t_all : 0.0);

	Big sum_abs, sum_sq, worst, errors, at_worst;
	for (int i = 0; i < K; ++i)
		for (int j = i; j < K; ++j)
		{
			if (i == j) sum_abs.add(pair_ones[i * K + i], i);
			sum_sq.add(pair_ones[i * K + j], i + j + (i != j)); // e^2 has each pair of bits twice
		}
	// with digits of seven bits: |e| is the sum of digit d times 2^(7d)
	for (size_t d = 0, p = 0; d < dsum.size(); ++d)
	{
		sum_abs.add(dsum[d], 7 * d);
		for (size_t f = d; f < dsum.size(); ++f, ++p) sum_sq.add(dprod[p], 7 * (d + f) + (d != f));
	}
	for (size_t i = 0; i < wce.size(); ++i) worst.add(wce[i], 64 * i);
	errors.add(nonzero, 0), at_worst.add(wce_count, 0);
	const double total = std::ldexp(1.0, n);
	printf("wce %s  pwce %.10g  pe %.10g  mae %.10g  mse %.10g\n", worst.str().c_str(), wce_count / total, nonzero / total,
		   sum_abs.value() / total, sum_sq.value() / total);
	// the same as exact integers, over all the inputs
	printf("counts: nonzero %s  sum_abs %s  sum_sq %s  wce_count %s\n", errors.shl(free_inputs).str().c_str(),
		   sum_abs.shl(free_inputs).str().c_str(), sum_sq.shl(free_inputs).str().c_str(), at_worst.shl(free_inputs).str().c_str());
	return 0;
}
