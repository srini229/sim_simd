#!/usr/bin/env python3
# Copyright (c) 2026 S Ramprasath
# Distributed under the Boost Software License, Version 1.0 (see the file LICENSE).
# SPDX-License-Identifier: BSL-1.0
# The test cases of sim, and the results it must give on them.
#
#   python3 gen.py                 writes cases/ and the file expected again
#   python3 gen.py --fuzz 300      300 random circuits: runs ../sim on each and compares
#           [--seed <s>] [--sim <path>]
#
# No result here comes from sim. A circuit is a list of gates, each a truth
# table on earlier nodes. Its values on all 2^n assignments are one Python
# integer of 2^n bits per node, and the metrics are counted on those integers.
# For up to 12 inputs they are also counted one assignment at a time, and the
# two counts must agree. The circuit is then written as a CNF, or as Verilog
# with a genlib library, in the many spellings that sim reads.
import os
import random
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ones_in = int.bit_count if hasattr(int, "bit_count") else lambda x: bin(x).count("1")


class Cell:
    """A function of its pins: bit r of table is its value when pin j is bit j of r."""

    def __init__(self, name, pins, table, exprs=(), out="O"):
        self.name, self.pins, self.table, self.exprs, self.out = name, list(pins), table, list(exprs), out


def cell(name, pins, fn, exprs, out="O"):
    pins = pins.split()
    table = 0
    for r in range(1 << len(pins)):
        table |= (fn(*[r >> j & 1 for j in range(len(pins))]) & 1) << r
    return Cell(name, pins, table, exprs, out)


# The library of the Verilog cases. Each cell has its function, written here
# in Python, and the genlib expressions that must mean the same.
LIB = [
    cell("inv", "a", lambda a: ~a, ["!a", "a'"]),
    cell("buf", "a", lambda a: a, ["a", "(a)"], "Y"),
    cell("and2", "a b", lambda a, b: a & b, ["a*b", "a&b", "a b"]),
    cell("nand2", "a b", lambda a, b: ~(a & b), ["!(a*b)", "(a b)'", "!a+!b"], "Y"),
    cell("or2", "a b", lambda a, b: a | b, ["a+b", "a|b", "a + b"]),
    cell("nor2", "a b", lambda a, b: ~(a | b), ["!(a+b)", "(a|b)'", "!a*!b"], "Z"),
    cell("xor2", "a b", lambda a, b: a ^ b, ["a^b", "a*!b+!a*b", "a ^ b"]),
    cell("xnor2", "a b", lambda a, b: ~(a ^ b), ["!(a^b)", "a*b+!a*!b", "(a^b)'"]),
    cell("andn2", "a b", lambda a, b: a & ~b, ["a*!b", "a&b'"]),
    cell("orn2", "a b", lambda a, b: a | ~b, ["a+!b", "a|b'"]),
    cell("mux2", "s a b", lambda s, a, b: (s & b) | (~s & a), ["s*b+!s*a", "(s&b)|(s'&a)", "!s a + s b"]),
    cell("maj3", "a b c", lambda a, b, c: (a & b) | (a & c) | (b & c), ["a*b+a*c+b*c", "a b + c (a + b)"]),
    cell("xor3", "a b c", lambda a, b, c: a ^ b ^ c, ["a^b^c", "(a^b)^c"]),
    cell("and3", "a b c", lambda a, b, c: a & b & c, ["a*b*c", "a b c"]),
    cell("or3", "a b c", lambda a, b, c: a | b | c, ["a+b+c", "a|b|c"]),
    cell("nand3", "a b c", lambda a, b, c: ~(a & b & c), ["!(a*b*c)", "a'+b'+c'"], "Y"),
    cell("nor3", "a b c", lambda a, b, c: ~(a | b | c), ["!(a+b+c)", "a'b'c'"], "Y"),
    cell("aoi21", "a b c", lambda a, b, c: ~((a & b) | c), ["!(a*b+c)", "(a b + c)'"], "Y"),
    cell("oai21", "a b c", lambda a, b, c: ~((a | b) & c), ["!((a+b)*c)", "((a|b) c)'"], "Y"),
    cell("ao22", "a b c d", lambda a, b, c, d: (a & b) | (c & d), ["a*b+c*d", "a b | c d"]),
    cell("aoi22", "a b c d", lambda a, b, c, d: ~((a & b) | (c & d)), ["!(a*b+c*d)", "(a b + c d)'"], "Y"),
    cell("oai22", "a b c d", lambda a, b, c, d: ~((a | b) & (c | d)), ["!((a+b)*(c+d))", "((a+b)(c+d))'"], "Y"),
    cell("and4", "a b c d", lambda a, b, c, d: a & b & c & d, ["a*b*c*d", "(a b)(c d)"]),
    cell("or4", "a b c d", lambda a, b, c, d: a | b | c | d, ["a+b+c+d"]),
    cell("xor4", "a b c d", lambda a, b, c, d: a ^ b ^ c ^ d, ["a^b^c^d", "(a^b)^(c^d)"]),
    cell("mux4", "s1 s0 a b c d", lambda s1, s0, a, b, c, d: (d if s0 else c) if s1 else (b if s0 else a),
         ["!s1*!s0*a+!s1*s0*b+s1*!s0*c+s1*s0*d", "s1'(s0' a + s0 b) + s1 (s0' c + s0 d)"]),
    cell("ao222", "a b c d e f", lambda a, b, c, d, e, f: (a & b) | (c & d) | (e & f), ["a*b+c*d+e*f", "a b + c d + e f"]),
    cell("mix6", "a b c d e f", lambda a, b, c, d, e, f: ((a ^ b) & (c | d)) ^ (e & ~f), ["((a^b)*(c+d))^(e*!f)"]),
    cell("muxb", "s d[0] d[1]", lambda s, d0, d1: (s & d1) | (~s & d0), ["s*d[1]+!s*d[0]"], "Z"),
    cell("tie0", "", lambda: 0, ["CONST0", "!CONST1"]),
    cell("tie1", "", lambda: 1, ["CONST1", "!CONST0"]),
]
CELL = {c.name: c for c in LIB}


def primes(rows, k):
    """Cubes (value, care) that cover the rows of the set and no other row: a few prime implicants."""
    cubes, found = {(r, (1 << k) - 1) for r in rows}, set()
    while cubes:
        merged, bigger, cs = set(), set(), sorted(cubes)
        for i, (v1, m1) in enumerate(cs):
            for v2, m2 in cs[i + 1:]:
                d = v1 ^ v2
                if m1 == m2 and d and not d & (d - 1):
                    bigger.add((v1 & ~d, m1 & ~d))
                    merged.update([(v1, m1), (v2, m2)])
        found |= cubes - merged
        cubes = bigger
    left, cover = set(rows), []
    while left:
        best = max(sorted(found), key=lambda c: sum(1 for r in left if r & c[1] == c[0]))
        cover.append(best)
        left = {r for r in left if r & best[1] != best[0]}
    return cover


def depends_on_all(table, k):
    return all(any((table >> r & 1) != (table >> (r ^ 1 << j) & 1) for r in range(1 << k)) for j in range(k))


def sum_of_products(table, pins, rng):
    """A genlib expression of the table, in one of the spellings."""
    k = len(pins)
    AND, OR, post = rng.choice(["*", "&", " "]), rng.choice(["+", "|", " + "]), rng.random() < 0.5
    flip = rng.random() < 0.3
    rows = [r for r in range(1 << k) if (table >> r & 1) != flip]
    terms = []
    for v, m in primes(rows, k):
        lits = [(pins[j] + "'" if post else "!" + pins[j]) if not v >> j & 1 else pins[j] for j in range(k) if m >> j & 1]
        terms.append(AND.join(lits) if lits else "CONST1")
    s = OR.join(terms) if terms else "CONST0"
    return "!(" + s + ")" if flip else s


MADE = {}


def random_cell(rng, k):
    """A cell of k pins with a random function that depends on each of them."""
    while True:
        table = rng.getrandbits(1 << k)
        if depends_on_all(table, k):
            break
    if (k, table) in MADE:
        return MADE[k, table]
    pins = rng.choice([list("abcdef"), ["A1", "A2", "B1", "B2", "C1", "C2"], ["in_%d" % j for j in range(6)]])[:k]
    c = Cell("f%d_%x" % (k, table), pins, table, out=rng.choice(["O", "Y", "out"]))
    c.exprs = [sum_of_products(table, pins, rng)]
    MADE[k, table] = c
    return c


class Circuit:
    """Nodes 0..n-1 are the inputs, node n + i is gate i. outs are the bits of e, least
    significant first, the last one the sign. free: inputs beyond the n that nothing reads."""

    def __init__(self, n):
        self.n, self.gates, self.outs, self.free = n, [], [], 0

    def add(self, c, fanins=()):
        assert len(fanins) == len(c.pins) and all(0 <= f < self.n + len(self.gates) for f in fanins)
        self.gates.append((c, list(fanins)))
        return self.n + len(self.gates) - 1

    def g(self, name, *fanins):
        return self.add(CELL[name], fanins)


def column(i, n):
    """Input i on all 2^n assignments: bit a is bit i of a."""
    period = 2 << i
    block = ((1 << (period // 2)) - 1) << (period // 2)
    return block * (((1 << (1 << n)) - 1) // ((1 << period) - 1))


def values(c):
    ones = (1 << (1 << c.n)) - 1
    v = [column(i, c.n) for i in range(c.n)]
    for cl, fanins in c.gates:
        rows = [ones]  # rows[r]: the assignments on which the fanins read r
        for f in fanins:
            rows = [r & ~v[f] for r in rows] + [r & v[f] for r in rows]
        y = 0
        for r, where in enumerate(rows):
            if cl.table >> r & 1:
                y |= where
        v.append(y)
    return v


def metrics(c):
    """wce, nonzero, sum_abs, sum_sq, wce_count: the largest |e|, and the counts over all inputs."""
    v = values(c)
    ones = (1 << (1 << c.n)) - 1
    e = [v[o] for o in c.outs]
    K, s = len(e), e[-1]
    # -e is ~e + 1; |e| is -e where the sign is set
    neg, carry = [], ones
    for k in range(K):
        x = e[k] ^ ones
        neg.append(x ^ carry)
        carry &= x
    a = [(s & neg[k]) | (e[k] & ~s) for k in range(K)]
    anywhere = 0
    for x in a:
        anywhere |= x
    nonzero = ones_in(anywhere)
    sum_abs = sum(ones_in(a[k]) << k for k in range(K))
    sum_sq = sum(ones_in(a[i] & a[j]) << (i + j) for i in range(K) for j in range(K))
    wce, at = 0, ones
    for k in reversed(range(K)):
        if at & a[k]:
            at &= a[k]
            wce |= 1 << k
    wce_count = ones_in(at) if wce else 0
    if c.n <= 12:  # the same, one assignment at a time
        errs = []
        for x in range(1 << c.n):
            val = sum((e[k] >> x & 1) << k for k in range(K))
            errs.append(abs(val - (1 << K) if val >> (K - 1) else val))
        worst = max(errs)
        slow = (worst, sum(1 for x in errs if x), sum(errs), sum(x * x for x in errs), errs.count(worst) if worst else 0)
        assert slow == (wce, nonzero, sum_abs, sum_sq, wce_count), "the two ways of counting differ"
    f = c.free
    return wce, nonzero << f, sum_abs << f, sum_sq << f, wce_count << f


def is_const0(c, node):
    return node >= c.n and not c.gates[node - c.n][1] and c.gates[node - c.n][0].table == 0


def write_cnf(c, path, rng, sign="plain", listed_free=0, holes=False, rows=0.3, in_order=False):
    """sign 'plain': the bits are e0..e<K-1>, the last one the sign. 'gap': the sign is named e<w-1> for a larger w,
    given by c n_outputs. 'none': the last bit, the constant 0, is left out, and c n_outputs gives K.
    listed_free: how many of the free inputs get a variable in no clause; the rest only count in c n_inputs.
    holes: the bits that are the constant 0 are left out, where a higher bit other than the sign is named
    (above that bit, sim takes a bit without a variable as a copy of the sign).
    in_order: the inputs are listed in their order here; the first ones are those sim keeps inside a register. rows: the share of gates written a clause a row."""
    nodes = c.n + len(c.gates)
    var = list(range(1, nodes + listed_free + 1))
    rng.shuffle(var)
    clauses = []
    for i, (cl, fanins) in enumerate(c.gates):
        y, k = var[c.n + i], len(fanins)
        if rng.random() < rows:
            for r in range(1 << k):
                clauses.append([y if cl.table >> r & 1 else -y] + [-var[f] if r >> j & 1 else var[f] for j, f in enumerate(fanins)])
        else:
            for value in (1, 0):
                for v, m in primes([r for r in range(1 << k) if (cl.table >> r & 1) == value], k):
                    clauses.append([y if value else -y] + [-var[f] if v >> j & 1 else var[f] for j, f in enumerate(fanins) if m >> j & 1])
    rng.shuffle(clauses)
    K = len(c.outs)
    head = ["c A test case of sim, written by gen.py."]
    ins = [var[i] for i in range(c.n)] + var[nodes:]
    if not in_order:
        rng.shuffle(ins)
    cut = rng.randrange(len(ins) + 1) if len(ins) > 3 and rng.random() < 0.3 else len(ins)
    for part in (ins[:cut], ins[cut:]):
        if part:
            head.append("c input_x " + " ".join(map(str, part)))
    if c.free > listed_free:
        head.append("c n_inputs %d" % (c.n + c.free))
    width = K + rng.randrange(1, 9) if sign == "gap" else K
    if sign != "plain":
        head.append("c n_outputs %d" % width)
    names = []
    top = max([k for k in range(K - 1) if not is_const0(c, c.outs[k])], default=-1)
    for k, o in enumerate(c.outs):
        if k == K - 1 and sign == "none":
            assert is_const0(c, o)
        elif k < top and holes and is_const0(c, o):
            pass
        else:
            names.append("c %d e%d" % (var[o], width - 1 if k == K - 1 else k))
    rng.shuffle(names)
    body = ["p cnf %d %d" % (len(var), len(clauses))]
    for cl in clauses:
        rng.shuffle(cl)
        body.append(" ".join(map(str, cl)) + " 0")
    with open(path, "w") as f:
        f.write("\n".join(head + names + body if rng.random() < 0.7 else head + body + names) + "\n")


def write_genlib(cells, path, rng):
    lines = ["# The cells of a test case of sim, written by gen.py."]
    for cl in cells:
        area = rng.choice(["1", "2.5", "0", "12"])
        expr = rng.choice(cl.exprs)
        if rng.random() < 0.2:
            lines.append("GATE %s %s\n    %s = %s ;" % (cl.name, area, cl.out, expr))
        else:
            lines.append("GATE %s %s %s=%s;" % (cl.name, area, cl.out, expr))
        if rng.random() < 0.3:
            lines.append("    PIN * UNKNOWN 1 999 1.0 0.2 1.0 0.2")
        if rng.random() < 0.2:
            lines.append("# " + cl.name + " has %d pins" % len(cl.pins))
    with open(path, "w") as f:
        f.write("\n".join(lines) + "\n")


def declare(rng, kind, stem, count):
    """Declarations of count bits as scalars and vectors. Returns the statements and, for each bit in the order sim
    takes them (a vector from its least significant bit), its name as (stem, index or None)."""
    stmts, bits, i, serial = [], [], 0, 0
    while i < count:
        w = min(count - i, rng.choice([1, 1, 1, 2, 3, 4, 8, count]))
        word = kind + rng.choice(["", "", " wire"]) if kind != "wire" else kind
        if w == 1 and rng.random() < 0.8:
            names = []
            for _ in range(min(count - i, rng.choice([1, 1, 2, 3]))):
                names.append("%s%d" % (stem, serial))
                serial += 1
            stmts.append("%s %s;" % (word, ", ".join(names)))
            bits += [(x, None) for x in names]
            i += len(names)
            continue
        name = "%s%d" % (stem, serial)
        serial += 1
        lo = rng.choice([0, 0, 0, 1, 5])
        hi = lo + w - 1
        signed = rng.choice(["", "", " signed"])
        if rng.random() < 0.6:
            stmts.append("%s%s [%d:%d] %s;" % (word, signed, hi, lo, name))
            bits += [(name, j) for j in range(lo, hi + 1)]
        else:
            stmts.append("%s%s [%d:%d] %s;" % (word, signed, lo, hi, name))
            bits += [(name, j) for j in range(hi, lo - 1, -1)]
        i += w
    return stmts, bits


def text(bit, rng=None):
    stem, j = bit
    if j is None:
        return stem
    if rng and rng.random() < 0.15:
        return "\\%s[%d] " % (stem, j)  # an escaped name ends at the blank
    return "%s[%d]" % (stem, j)


def constant(bits, rng):
    """A sized constant: bits[0] is its least significant bit."""
    value = sum(b << i for i, b in enumerate(bits))
    w = len(bits)
    return rng.choice(["%d'b%s" % (w, format(value, "0%db" % w)), "%d'h%x" % (w, value), "%d'H%X" % (w, value),
                       "%d'o%o" % (w, value), "%d'd%d" % (w, value), "%d'sb%s" % (w, format(value, "b"))])


def write_verilog(c, vpath, gpath, rng):
    cells = []
    for cl, _ in c.gates:
        if cl not in cells:
            cells.append(cl)
    rng.shuffle(cells)
    write_genlib(cells, gpath, rng)
    K = len(c.outs)
    in_decl, in_bits = declare(rng, "input", "x", c.n + c.free)
    out_decl, out_bits = declare(rng, "output", "e", K)
    # the free inputs are any of the declared ones
    order = list(range(c.n + c.free))
    rng.shuffle(order)
    net = {i: in_bits[order[i]] for i in range(c.n)}

    # a gate may drive an output bit itself; the other bits are assigned
    drives = {}
    for k, o in enumerate(c.outs):
        if o >= c.n and o not in drives and rng.random() < 0.5:
            drives[o] = k
    wires, stmts, const = [], [], {}
    spare = rng.randrange(4, 12)
    wire_decl, wire_bits = declare(rng, "wire", "t", spare)
    for i, (cl, fanins) in enumerate(c.gates):
        node = c.n + i
        if not fanins and node not in drives and rng.random() < 0.6:
            const[node] = cl.table & 1  # written as 1'b0 or 1'b1 where it is read
            continue
        if node in drives:
            net[node] = out_bits[drives[node]]
        elif wire_bits and rng.random() < 0.2:
            net[node] = wire_bits.pop()
        else:
            net[node] = (rng.choice(["n%d", "w_%d", "\\g$%d ", "\\n.%d "]) % node, None)
            if rng.random() < 0.5 and not net[node][0].startswith("\\"):
                wires.append(net[node][0])

    def operand(node):
        if node in const:
            return "1'b%d" % const[node]
        return text(net[node], rng)

    for i, (cl, fanins) in enumerate(c.gates):
        node = c.n + i
        if node in const:
            continue
        if not fanins and rng.random() < 0.5:
            stmts.append("assign %s = 1'b%d;" % (operand(node), cl.table & 1))
            continue
        pins = [(p, operand(f)) for p, f in zip(cl.pins, fanins)] + [(cl.out, operand(node))]
        rng.shuffle(pins)
        conn = ", ".join(".%s(%s)" % ("\\" + p + " " if "[" in p else p, x) for p, x in pins)
        attr = rng.choice(["", "", "", "(* keep *) "])
        stmts.append("%s%s %s (%s);" % (attr, cl.name, rng.choice(["u%d", "U_%d", "\\inst$%d "]) % i, conn))

    # the output bits that no gate drives, a run of bits of one vector in one statement
    k = 0
    while k < K:
        if drives.get(c.outs[k]) == k:
            k += 1
            continue
        run = [k]
        stem, j = out_bits[k]
        while j is not None and run[-1] + 1 < K and out_bits[run[-1] + 1][0] == stem and drives.get(c.outs[run[-1] + 1]) != run[-1] + 1 \
                and rng.random() < 0.7:
            run.append(run[-1] + 1)
        if len(run) == 1:
            stmts.append("assign %s = %s;" % (text(out_bits[k], rng), operand(c.outs[k])))
        else:
            # the first part of a concatenation is the most significant
            parts, i = [], 0
            while i < len(run):
                consts = []  # the constants from here on become one sized constant
                for r in run[i:]:
                    if c.outs[r] not in const:
                        break
                    consts.append(const[c.outs[r]])
                if len(consts) > 1 and rng.random() < 0.7:
                    parts.append(constant(consts, rng))
                    i += len(consts)
                else:
                    parts.append(operand(c.outs[run[i]]))
                    i += 1
            left = "%s[%d:%d]" % (stem, out_bits[run[-1]][1], out_bits[run[0]][1])
            if rng.random() < 0.3:
                left = "{" + ", ".join(text(out_bits[r]) for r in reversed(run)) + "}"
            right = parts[0] if len(parts) == 1 else "{" + ", ".join(reversed(parts)) + "}"
            stmts.append("assign %s = %s;" % (left, right))
        k = run[-1] + 1

    rng.shuffle(stmts)
    # the declarations in any order, but the outputs in theirs: that is the order of the bits of e
    decl = in_decl + wire_decl + ["wire %s;" % w for w in wires]
    rng.shuffle(decl)
    for j, (at, d) in enumerate(zip(sorted(rng.randrange(len(decl) + 1) for _ in out_decl), out_decl)):
        decl.insert(at + j, d)
    ports = []
    for stem, _ in in_bits + out_bits:
        if stem not in ports:
            ports.append(stem)
    lines = ["// A test case of sim, written by gen.py.", "/* The outputs are the bits of the error,",
             "   in the order they are declared. */"]
    lines.append("%smodule %s (%s);" % (rng.choice(["", "(* top = 1 *)\n"]), rng.choice(["top", "\\case$1 ", "miter"]), ", ".join(ports)))
    for s in decl + stmts:
        if rng.random() < 0.15:
            s = s.replace(", ", ",\n      ", 1)
        lines.append("  " + s + rng.choice(["", "", "", "  // a comment", " /* a comment */"]))
    lines.append("endmodule")
    with open(vpath, "w") as f:
        f.write("\n".join(lines) + "\n")


# ---------------------------------------------------------------- circuits

def random_circuit(rng, n, gates, outs, pick, near=0.6, reach=12):
    """gates random gates, each on earlier nodes (with probability near, on one of the last reach nodes);
    the bits of e are outs of the nodes, mostly late ones."""
    c = Circuit(n)
    for _ in range(gates):
        nodes = c.n + len(c.gates)
        cl = pick(rng, nodes)
        fan = []
        while len(fan) < len(cl.pins):
            f = rng.randrange(max(0, nodes - max(reach, len(cl.pins))), nodes) if rng.random() < near else rng.randrange(nodes)
            if f not in fan:
                fan.append(f)
        c.add(cl, fan)
    nodes = c.n + len(c.gates)
    c.outs = [rng.randrange(max(0, nodes - 3 * outs), nodes) if rng.random() < 0.9 else rng.randrange(nodes) for _ in range(outs)]
    return c


def lib_cells(rng, nodes):
    while True:
        cl = rng.choice(LIB)
        if len(cl.pins) <= nodes:
            return cl


def any_function(most=6):
    def pick(rng, nodes):
        return random_cell(rng, min(nodes, rng.choice([k for k in (1, 2, 2, 2, 3, 3, 3, 4, 5, 6) if k <= most])))
    return pick


def add(c, xs, ys, carry=None):
    """xs + ys (+ carry): one bit more than the longer of them."""
    zero = None
    out = []
    for i in range(max(len(xs), len(ys))):
        if i >= len(xs) or i >= len(ys):
            zero = zero if zero is not None else c.g("tie0")
        x, y = xs[i] if i < len(xs) else zero, ys[i] if i < len(ys) else zero
        if carry is None:
            out.append(c.g("xor2", x, y))
            carry = c.g("and2", x, y)
        else:
            out.append(c.g("xor3", x, y, carry))
            carry = c.g("maj3", x, y, carry)
    return out + [carry]


def subtract(c, xs, ys):
    """xs - ys as a two's complement number of one bit more: xs + ~ys + 1, the sign where there is no carry."""
    s = add(c, xs, [c.g("inv", y) for y in ys], c.g("tie1"))
    return s[:-1] + [c.g("inv", s[-1])]


def multiply(c, xs, ys, keep=lambda i, j: True):
    """xs * ys from the partial products that keep allows."""
    acc = []
    for j, y in enumerate(ys):
        row = [x for x in ((c.g("and2", x, y) if keep(i, j) else None) for i, x in enumerate(xs))]
        zero = c.g("tie0")
        row = [zero] * j + [zero if r is None else r for r in row]
        acc = add(c, acc, row)[:len(xs) + len(ys)] if acc else row
    return acc


def adder_miter(n, low):
    """An n-bit adder against one whose low bits are ORs (the lower-part OR adder)."""
    c = Circuit(2 * n)
    xs, ys = list(range(n)), list(range(n, 2 * n))
    exact = add(c, xs, ys)
    approx = [c.g("or2", xs[i], ys[i]) for i in range(low)]
    approx += add(c, xs[low:], ys[low:], c.g("and2", xs[low - 1], ys[low - 1]))
    c.outs = subtract(c, exact, approx)
    return c


def multiplier_miter(n, cut, bias=None):
    """An n-bit multiplier against one without the partial products below column cut, plus a constant at bit bias."""
    c = Circuit(2 * n)
    xs, ys = list(range(n)), list(range(n, 2 * n))
    exact = multiply(c, xs, ys)
    approx = multiply(c, xs, ys, lambda i, j: i + j >= cut)
    if bias is not None:
        approx = add(c, approx, [c.g("tie0")] * bias + [c.g("tie1")])[:2 * n]
    c.outs = subtract(c, exact, approx)
    return c


def cones(rng, inside, sets, gates):
    """Blocks of logic, each on its own set of the inputs after the first `inside`, joined at the end.
    What a block computes comes back whenever the other inputs change, which is where the schedule of sim
    keeps a table. sets: the inputs of each block; gates: how many gates each has, in one chain."""
    c = Circuit(inside + 1 + max(max(s) for s in sets))
    tops = []
    for mine, count in zip(sets, gates):
        ins = [inside + i for i in mine]
        own, last = [], ins[-1]
        for i in range(count):
            fan = []
            for f in (last, ins[i % len(ins)], rng.choice(own[-8:-1] or ins)):
                if f not in fan:
                    fan.append(f)
            last = c.add(random_cell(rng, len(fan)), fan)
            own.append(last)
        tops.append(own[-4:])
    for k in range(4):
        x = tops[0][k]
        for t in tops[1:]:
            x = c.g("xor2", x, t[k])
        for j in range(k, inside, 4):
            x = c.g("xor2", x, j)
        c.outs.append(x)
    return c


def chain(rng, n, length):
    """A long chain: each gate reads the two before it and the next input in turn."""
    c = Circuit(n)
    a, b = 0, 1
    for i in range(length):
        a, b = b, c.add(random_cell(rng, 3), [a, b, (i + 2) % n])
    c.outs = [c.n + len(c.gates) - 1 - 7 * k for k in range(6)]
    return c


def wide_then_narrow(rng, n, width):
    """width values that are all computed before the first of them is read: more than the registers hold."""
    c = Circuit(n)
    layer, seen = [], set()
    pool = list(range(n))
    while len(layer) < width:
        a, b = rng.sample(pool, 2)
        name = rng.choice(["and2", "andn2", "nor2", "or2", "orn2", "nand2"])
        if (name, a, b) in seen:
            continue
        seen.add((name, a, b))
        layer.append(c.g(name, a, b))
        if len(layer) % 64 == 0:
            pool = list(range(n)) + layer[-200:]
    outs = [layer[i::6] for i in range(6)]
    for part in outs:
        x = part[0]
        for y in part[1:]:
            x = c.g("xor2", x, y)
        c.outs.append(x)
    return c


def syntax_case():
    """A module that uses every form of Verilog that sim reads, and the same circuit built here."""
    verilog = r"""// Every form of Verilog that sim reads, in one small module.
/* A comment
   of two lines. */
(* top = 1, keep *)
module \syntax$top (a, b, \c.d , v, w, lo, e);
  input a, b;                    // two names in one declaration
  input wire \c.d ;              // an escaped name ends at the blank
  input [2:0] v;                 // v[0] is the least significant bit
  input wire signed [0:1] w;     // here w[1] is
  output [1:0] lo;               // the bits of the error: lo[0], lo[1],
  output wire signed [2:5] e;    // then e[5], e[4], e[3] and e[2], the sign
  wire n1, n2, n3;
  wire [3:0] t, k;
  wire [0:2] j;
  wire [7:0] d;
  wire signed [3:0] sb;
  assign k = 4'hA;               // k[3] and k[1] are 1
  assign j = 3'o5;               // j[0] and j[2] are 1
  assign d = 8'd200;             // d[7], d[6] and d[3] are 1
  assign sb = 4'sb1010;          // sb[3] and sb[1] are 1
  and2 u1 (.a(a), .b(b), .O(n1));
  (* keep *) xor3 \u$2 (.O(n2), .c(v[0]), .a(\c.d ), .b(w[0]));
  mux2 u3 (.s(v[1]),
           .a(n1),
           .b(n2), .O(t[0]));
  or2 u4 (.a(t[0]), .b(1'b0), .O(t[1]));              // a constant on a pin
  inv u5 (.a(\v[2] ), .O(t[2]));                      // the escaped name of a bit
  maj3 u6 (.a({w[1]}), .b(t[1]), .c(t[2]), .O(t[3])); // a concatenation of one bit
  and2 u7 (.a(k[1]), .b(t[3]), .O(n3));
  /* gates may come before the nets they read */
  andn2 u10 (.a(n5), .b(n4), .O(n6));
  or2 u9 (.a(d[3]), .b(sb[0]), .O(n5));
  xor2 u8 (.a(j[1]), .b(n3), .O(n4));
  assign lo = t[1:0];
  assign {e[5], e[4]} = {n6, n2};
  assign e[2:3] = 2'B01;                              // e[3] is 1, e[2] is 0
endmodule

module unused (a);   // only the first module is read
  input a;
endmodule
"""
    genlib = """# A library in the spellings that sim reads.
GATE inv   1  O=!a;            PIN * INV 1 999 1 0 1 0
GATE and2  2  O=a*b;
  PIN a NONINV 1 999 1 0 1 0
  PIN b NONINV 1 999 1 0 1 0
GATE or2 2 O = a + b ;          # blanks around the operator
GATE xor2 3
     O=a^b;                     # a statement of two lines
GATE andn2 2 O=a&b';            # & is and, a trailing ' is not
GATE xor3 5 O=(a^b)^c;
GATE mux2 3 O=(s b)|(s' a);     # two names side by side are an and, | is or
GATE maj3 4 O=a b + c (a + b);
GATE zero 0 O=CONST0;
GATE one 0 O=CONST1;
LATCH dff 1 Q=D;                # only the GATE statements are read
"""
    c = Circuit(8)  # a, b, c.d, v[0], v[1], v[2], w[1], w[0]
    n1 = c.g("and2", 0, 1)
    n2 = c.g("xor3", 2, 7, 3)
    t0 = c.g("mux2", 4, n1, n2)
    t3 = c.g("maj3", 6, t0, c.g("inv", 5))
    c.outs = [t0, t0, c.g("inv", t3), n2, c.g("tie1"), c.g("tie0")]
    return verilog, genlib, c


class Suite:
    def __init__(self, folder):
        self.folder, self.lines = folder, []
        os.makedirs(folder, exist_ok=True)

    def cnf(self, name, c, seed=1, **how):
        write_cnf(c, os.path.join(self.folder, name + ".cnf"), random.Random(seed), **how)
        self.record(c, name + ".cnf")

    def verilog(self, name, c, seed=1):
        write_verilog(c, os.path.join(self.folder, name + ".v"), os.path.join(self.folder, name + ".genlib"), random.Random(seed))
        self.record(c, name + ".v " + name + ".genlib")

    def record(self, c, files):
        self.lines.append(" ".join(map(str, metrics(c))) + " " + files)

    def sweep(self):
        """The folder holds the cases of this run and nothing else."""
        mine = {f for line in self.lines for f in line.split()[5:]}
        for f in os.listdir(self.folder):
            if f not in mine:
                os.remove(os.path.join(self.folder, f))


def write_cases(folder):
    s = Suite(folder)
    R = random.Random

    # one block or a few: fewer assignments than a register holds, exactly as many, and more
    for n in (1, 2, 3, 5, 6, 7, 8, 9, 10, 11):
        s.cnf("small%02d" % n, random_circuit(R(100 + n), n, 8 + 6 * n, min(n + 1, 6), any_function()), seed=n)
        s.verilog("small%02d" % n, random_circuit(R(200 + n), n, 8 + 6 * n, min(n + 1, 6), lib_cells), seed=n)

    # every function of two inputs, and of three: each kind of instruction, and an error of 256 bits
    c = Circuit(10)
    r = R(1)
    for table in range(16):
        c.outs.append(c.add(Cell("", "ab", table), r.sample(range(10), 2)))
    s.cnf("every2", c)
    c = Circuit(12)
    for table in range(256):
        c.outs.append(c.add(Cell("", "abc", table), r.sample(range(12), 3)))
    s.cnf("every3", c, rows=1.0)
    # gates of four, five and six inputs, some of which ignore an input
    c = Circuit(12)
    for i in range(60):
        k = r.choice([4, 5, 6])
        c.add(Cell("", "abcdef"[:k], r.getrandbits(1 << k)), r.sample(range(c.n + len(c.gates)), k))
    c.outs = list(range(c.n + 52, c.n + 60))
    s.cnf("wide_gates", c, rows=0.5)
    # each cell of the library at least once
    c = Circuit(12)
    for cl in LIB * 2:
        c.add(cl, r.sample(range(c.n + len(c.gates)), len(cl.pins)))
    c.outs = [c.n + len(c.gates) - 1 - 3 * i for i in range(10)]
    s.verilog("every_cell", c)
    s.verilog("random_cells", random_circuit(R(2), 10, 90, 6, any_function()))

    # arithmetic: errors of both signs, and many live values
    s.verilog("adder8", adder_miter(8, 4))
    s.cnf("adder10", adder_miter(10, 6))
    s.cnf("mult6", multiplier_miter(6, 5))
    s.verilog("mult7", multiplier_miter(7, 6, bias=4))
    s.cnf("mult8", multiplier_miter(8, 7, bias=5), rows=0.0)

    # an error of 70 bits
    s.verilog("error70", random_circuit(R(3), 11, 300, 70, lib_cells))
    s.cnf("error130", random_circuit(R(4), 13, 400, 130, any_function(4)))

    # blocks of logic on separate inputs: the schedule keeps tables; and many levels
    s.cnf("cones", cones(R(5), 8, [range(0, 5), range(5, 9), range(9, 12)], [200, 200, 200]), in_order=True)
    s.cnf("cones_no_inside", cones(R(6), 0, [range(0, 7), range(7, 13), range(13, 19)], [150, 150, 150]), in_order=True)
    # two blocks share three inputs with a third: the table of one takes instructions that the other counted on
    s.cnf("cones_shared", cones(R(17), 8, [range(5, 9), [0, 1, 2], [0, 1, 2, 3], [0, 1, 2, 4]], [450, 240, 80, 60]), in_order=True)
    s.verilog("levels", random_circuit(R(7), 20, 500, 8, lib_cells, near=0.8, reach=30))
    s.cnf("chain", chain(R(8), 17, 500))

    # more values alive than the registers hold
    s.cnf("spill", wide_then_narrow(R(9), 14, 700), rows=0.0)

    # inputs that the error does not depend on
    c = random_circuit(R(11), 9, 60, 5, any_function())
    c.free = 5
    s.cnf("free_listed", c, listed_free=5)
    c = random_circuit(R(12), 6, 40, 4, any_function())
    c.free = 70
    s.cnf("free_counted", c, listed_free=2)
    c = random_circuit(R(13), 10, 80, 5, lib_cells)
    c.free = 3
    s.verilog("free_inputs", c)

    # error bits that are an input, an inverted input, a constant, or the same node twice
    c = Circuit(11)
    x = c.g("xor3", 2, 3, 4)
    c.outs = [0, c.g("inv", 1), x, 9, c.g("tie1"), x, c.g("tie0"), c.g("and2", x, 10)]
    s.cnf("input_bits", c)
    s.verilog("input_bits", c)
    c = Circuit(9)
    c.outs = [8, 0]  # two inputs alone, one of them the sign
    s.cnf("inputs_only", c)

    # the sign: an error that is only a sign, the most negative value, and constants
    c = Circuit(4)
    c.outs = [c.g("and4", 0, 1, 2, 3)]
    s.cnf("sign_only", c)
    c = Circuit(9)
    c.outs = [c.g("tie0"), c.g("tie0"), c.g("and3", 0, 4, 8)]
    s.verilog("most_negative", c)
    s.cnf("most_negative", c)
    c = random_circuit(R(16), 9, 60, 7, any_function())
    c.outs[1] = c.outs[4] = c.g("tie0")
    s.cnf("holes", c, holes=True)
    c = Circuit(3)
    c.free = 2
    c.outs = [c.g("tie1"), c.g("tie0"), c.g("tie1")]  # always -3
    s.verilog("constant", c)
    s.cnf("constant", c, listed_free=1)
    c = Circuit(10)
    x = c.g("xor2", 0, 9)
    y = c.g("andn2", c.g("or2", 0, 9), c.g("and2", 0, 9))  # the same function, built another way
    c.outs = [c.g("xor2", x, y), c.g("and2", c.g("xor2", x, y), 5)]
    s.cnf("always_zero", c)
    s.verilog("always_zero", c)

    # Most error bits the constant 0, and a negative error in some blocks only: the sign is an AND of
    # inputs far apart, so whichever inputs are inside a register, a block has a negative error only where
    # the others of the four are 1. The second bit from the top is the sign too and bit 0 is 1 under it,
    # so the largest |e| is a negative error of fewer bits, with bits where e has the constant 0.
    for name, n, K, at in (("zero_slices", 14, 8, (0, 2, 5)), ("zero_slices_wide", 13, 70, (0, 33, 65))):
        c = Circuit(n)
        far = [0, n // 3, 2 * n // 3, n - 1]
        rest = [i for i in range(n) if i not in far]
        f = [c.g("xor3", *rest[:3]), c.g("xor2", c.g("and3", *rest[3:6]), rest[6]), c.g("xor3" if n == 14 else "xor2", *rest[7:])]
        sign, zero = c.g("and4", *far), c.g("tie0")
        c.outs = [zero] * (K - 2) + [sign, sign]
        c.outs[at[0]], c.outs[at[1]], c.outs[at[2]] = c.g("or2", sign, f[0]), f[1], f[2]
        s.cnf(name, c)
        if K == 8:
            s.verilog(name, c)

    # c n_outputs: the sign far above the other bits, and no sign at all
    c = random_circuit(R(14), 10, 70, 6, any_function())
    s.cnf("sign_gap", c, sign="gap")
    c = random_circuit(R(15), 10, 70, 5, any_function())
    c.outs.append(c.g("tie0"))
    s.cnf("unsigned", c, sign="none")

    verilog, genlib, c = syntax_case()
    for name, body in (("syntax.v", verilog), ("syntax.genlib", genlib)):
        with open(os.path.join(folder, name), "w") as f:
            f.write(body)
    s.record(c, "syntax.v syntax.genlib")
    s.sweep()
    return s.lines


def fuzz(count, seed, sim):
    settings = [{}, {"SIM_CACHE": "0"}, {"SIM_CACHE_MB": "0"}, {"SIM_THREADS": "2"}, {"SIM_THREADS": "3", "SIM_CACHE": "0"},
                {"SIM_THREADS": "7"}, {"SIM_CACHE_SCHEDULE": "2"}]
    rng = random.Random(seed)
    with tempfile.TemporaryDirectory() as tmp:
        for i in range(count):
            n = rng.choice([1, 2, 3, 4, 6, 7, 8, 9, 9, 10, 10, 11, 12, 12, 13, 14, 14, 15, 16])
            gates, outs = rng.randrange(1, 40 * n), rng.randrange(1, 12)
            near, reach = rng.random(), rng.randrange(2, 40)
            as_verilog = rng.random() < 0.4
            c = random_circuit(rng, n, gates, outs, lib_cells if as_verilog else any_function(), near, reach)
            base = os.path.join(tmp, "f%d" % i)
            if as_verilog:
                c.free = rng.choice([0, 0, 1, 3])
                write_verilog(c, base + ".v", base + ".genlib", rng)
                args = [base + ".v", base + ".genlib"]
            else:
                c.free = rng.choice([0, 0, 1, 4, 60])
                sign = rng.choice(["plain", "plain", "gap"])
                if rng.random() < 0.15:
                    c.outs.append(c.g("tie0"))
                    sign = "none"
                write_cnf(c, base + ".cnf", rng, sign=sign, listed_free=rng.randrange(c.free + 1), rows=rng.random())
                args = [base + ".cnf"]
            want = metrics(c)
            env = rng.choice(settings)
            run = subprocess.run([sim] + args, env={**os.environ, **env}, capture_output=True, text=True)
            got = None
            for line in run.stdout.splitlines():
                w = line.split()
                if line.startswith("wce "):
                    got = [int(w[1])]
                if line.startswith("counts:") and got:
                    got += [int(w[2]), int(w[4]), int(w[6]), int(w[8])]
            if run.returncode or got != list(want):
                keep = os.path.join(HERE, "failed")
                os.makedirs(keep, exist_ok=True)
                for a in args:
                    with open(a) as f, open(os.path.join(keep, os.path.basename(a)), "w") as out:
                        out.write(f.read())
                print("FAIL: circuit %d of seed %d, kept in %s" % (i, seed, keep))
                print("  %s sim %s" % (" ".join("%s=%s" % kv for kv in env.items()), " ".join(os.path.basename(a) for a in args)))
                print("  expected wce %d and counts %d %d %d %d" % want)
                print("  sim gave %s (exit %d) %s" % (got, run.returncode, run.stderr.strip()))
                return 1
    print("fuzz: %d random circuits of seed %d give the expected results" % (count, seed))
    return 0


def main():
    args = sys.argv[1:]
    def option(name, default):
        return args[args.index(name) + 1] if name in args else default
    if "--fuzz" in args:
        seed = int(option("--seed", random.SystemRandom().randrange(1 << 30)))
        return fuzz(int(option("--fuzz", 300)), seed, option("--sim", os.path.join(HERE, "..", "sim")))
    lines = write_cases(os.path.join(HERE, "cases"))
    with open(os.path.join(HERE, "expected"), "w") as f:
        f.write("# wce, then the counts nonzero, sum_abs, sum_sq and wce_count, then the files of the case.\n")
        f.write("# Written by gen.py, from its own count of every assignment. Do not edit.\n")
        f.write("\n".join(lines) + "\n")
    print("%d cases in %s" % (len(lines), os.path.join(HERE, "cases")))
    return 0


if __name__ == "__main__":
    sys.exit(main())
