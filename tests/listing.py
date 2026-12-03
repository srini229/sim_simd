#!/usr/bin/env python3
# Copyright (c) 2026 S Ramprasath
# Distributed under the Boost Software License, Version 1.0 (see the file LICENSE).
# SPDX-License-Identifier: BSL-1.0
# Checks the assembly file that sim --asm writes, on the cases of expected.
#
#   python3 listing.py [<sim>]     the default is ../sim
#
# Nothing here trusts a comment of the listing. Each listing is carried out by
# hand: an instruction, read as text, is applied to truth tables over all the
# inputs, one Python integer of 2^n bits per register and per slot. Then:
#   1. What an instruction leaves must be what its comment says it computes,
#      the formula worked out on the names that earlier lines gave.
#   2. The error bits that the last instructions store must give the counts of
#      the file expected, which gen.py counted on its own.
#   3. For a CNF, every clause whose variables the listing names must hold.
#   4. The lines given for a gate must be lines of that gate in the file.
#   5. Where the GNU assembler and objcopy are at hand, the listing is
#      assembled, and the bytes must be those in the comments: the text and the
#      machine code that sim runs are then the same program.
# Cases of more than 20 enumerated inputs are left out.
import os
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ones_in = int.bit_count if hasattr(int, "bit_count") else lambda x: bin(x).count("1")
SETTINGS = ["", "SIM_CACHE=0", "SIM_CACHE_MB=0.01"]
MOST = 20


class Wrong(Exception):
    pass


def formula(text, value):
    """The value of a formula of the listing; value(name) gives that of a name."""
    words = []
    for w in text.split():
        tail = []
        for lead in ("maj(", "~(", "("):
            while w.startswith(lead):
                words.append(lead)
                w = w[len(lead):]
        while w.endswith(")") or w.endswith(","):
            tail.insert(0, w[-1])
            w = w[:-1]
        if w:
            words.append(w)
        words += tail
    pos = [0]

    def peek():
        return words[pos[0]] if pos[0] < len(words) else None

    def take(what=None):
        w = peek()
        if w is None or (what is not None and w != what):
            raise Wrong("cannot read the formula %r" % text)
        pos[0] += 1
        return w

    def atom():
        w = take()
        if w in ("(", "~("):
            v = choice()
            take(")")
            return v if w == "(" else ~v
        if w == "maj(":
            a = chain()
            take(",")
            b = chain()
            take(",")
            c = chain()
            take(")")
            return (a & b) | (a & c) | (b & c)
        return value(w)

    def chain():
        v = atom()
        while peek() in ("&", "|", "^"):
            op = take()
            w = atom()
            v = v & w if op == "&" else v | w if op == "|" else v ^ w
        return v

    def choice():
        v = chain()
        if peek() == "?":
            take()
            a = chain()
            take(":")
            b = chain()
            v = (v & a) | (~v & b)
        return v

    v = choice()
    if peek() is not None:
        raise Wrong("cannot read the formula %r" % text)
    return v


class Listing:
    def __init__(self, path, source):
        self.lines = open(path).read().split("\n")
        self.arm = self.lines[0].startswith("//")
        mark = "//" if self.arm else "#"
        self.source = source
        self.slot, self.reg, self.env, self.error = {}, {}, {}, {}
        self.x1 = 0
        self.code = bytearray()
        self.gates = []  # (lines, what) of every gate that an instruction names
        inputs = []
        for line in self.lines:
            m = re.match(re.escape(mark) + r"   slot (\d+)\s+(\S+)\s+bit \d+ of ", line)
            if m:
                inputs.append((int(m.group(1)), m.group(2)))
            m = re.match(re.escape(mark) + r"   slot (\d+)\s+error bit (\d+) = (\S+)", line)
            if m:
                self.error[int(m.group(2))] = (int(m.group(1)), m.group(3).rstrip(","))
            m = re.search(r"the values, (\d+) bytes a slot", line)
            if m:
                self.bytes = int(m.group(1))
        self.n = len(inputs)
        if self.n > MOST:
            return
        self.mask = (1 << (1 << self.n)) - 1
        for j, (slot, name) in enumerate(inputs):
            v = ((1 << (1 << j)) - 1) << (1 << j)  # bit r of v is bit j of r
            for k in range(j + 1, self.n):
                v |= v << (1 << k)
            self.slot[slot] = self.env[name] = v
        pat = re.compile(r"\t(.*?)\s+" + re.escape(mark) + (r" ([0-9a-f]{8})" if self.arm else r" ([0-9a-f]{2}(?: [0-9a-f]{2})*)") + r"(?:\s+(.*))?$")
        for number, line in enumerate(self.lines, 1):
            m = pat.match(line)
            if not m:
                continue
            insn, code, why = m.group(1), m.group(2), (m.group(3) or "").strip()
            self.code += bytes.fromhex(code)[::-1] if self.arm else bytes.fromhex(code)
            try:
                left = (self.run_arm if self.arm else self.run_x86)(insn)
                self.check(left, why)
            except Wrong as e:
                raise Wrong("line %d (%s): %s" % (number, insn.strip(), e))

    def value(self, name):
        if name in ("0", "1"):
            return self.mask if name == "1" else 0
        inv = name.startswith("~")
        if name[inv:] not in self.env:
            raise Wrong("the name %s is used before a line gives it" % name[inv:])
        return self.env[name[inv:]] ^ (self.mask if inv else 0)

    def check(self, left, why):
        def same(name, what):
            if left != self.value(name):
                raise Wrong("%s is not %s" % (what, name))

        if " = " in why and not why.startswith(("load ", "keep ", "store ", "a copy ")):
            m = re.search(r"\s+(?=" + re.escape(self.source) + r":\d)", why)
            said, gates = (why[:m.start()], why[m.end():]) if m else (why, "")
            name, text = said.split(" = ", 1)
            if formula(text, self.value) & self.mask != left:
                raise Wrong("the instruction does not leave %s" % text.strip())
            inv = name.startswith("~")
            self.env[name[inv:]] = left ^ (self.mask if inv else 0)
            for g in gates.split(", "):
                m = re.fullmatch(re.escape(self.source) + r":(\d+)(?:-(\d+))? (.*)", g.strip())
                if not m:
                    raise Wrong("cannot read the gates %r" % gates)
                self.gates.append((int(m.group(1)), int(m.group(2) or m.group(1)), m.group(3)))
        elif why.startswith("load "):
            same(why[5:].rsplit(" (slot", 1)[0], "what is loaded")
        elif why.startswith("keep "):
            same(why[5:].split(" in slot ")[0], "what is kept")
        elif why.startswith("store "):
            same(why[6:].split(" in slot ")[0], "what is stored")
        elif why.startswith("a copy of "):
            same(why[10:].split(", which")[0], "the copy")
        elif why.startswith("all ones") or why in ("0", "1"):
            same("0" if why == "0" else "1", "the register")
        elif why.endswith(" inverted"):
            same(why.split(": ")[0], "the complement")

    # one x86 instruction, the destination last; returns what it leaves
    def run_x86(self, insn):
        name, _, rest = insn.replace("{disp8}", "").strip().partition(" ")
        ops = [o.strip() for o in rest.split(",")] if rest.strip() else []

        def at(o):
            m = re.fullmatch(r"(\d+)\(%rdi\)", o)
            if not m or int(m.group(1)) % self.bytes:
                raise Wrong("cannot read the operand " + o)
            return int(m.group(1)) // self.bytes

        def rd(o):
            if o.startswith("%"):
                if o not in self.reg:
                    raise Wrong(o + " is read before it is written")
                return self.reg[o]
            return self.slot.get(at(o), 0)

        if name in ("vzeroupper", "ret", ".p2align"):
            return None
        if name in ("vmovdqa", "vmovdqa64"):
            v = rd(ops[0])
            if ops[1].startswith("%"):
                self.reg[ops[1]] = v
            else:
                self.slot[at(ops[1])] = v
            return v
        if name == "vpternlogq":
            t, v = int(ops[0].lstrip("$"), 16), 0
            # an operand that the table ignores need not hold anything yet (the destination is the first of them)
            a, b, c = [rd(ops[3 - j]) if any((t >> i ^ t >> (i ^ 4 >> j)) & 1 for i in range(8)) else 0 for j in range(3)]
            for i in range(8):
                if t >> i & 1:
                    v |= (a if i & 4 else ~a) & (b if i & 2 else ~b) & (c if i & 1 else ~c)
        elif name == "vpcmpeqd" and ops[0] == ops[1]:
            v = self.mask
        elif name in ("vpand", "vpor", "vpxor", "vpandn"):
            a, b = rd(ops[0]), rd(ops[1])
            v = b & a if name == "vpand" else b | a if name == "vpor" else b ^ a if name == "vpxor" else ~b & a
        else:
            raise Wrong("an instruction that sim does not generate")
        self.reg[ops[-1]] = v & self.mask
        return v & self.mask

    # one AArch64 instruction, the destination first
    def run_arm(self, insn):
        name, _, rest = insn.strip().partition(" ")
        if name == "ret":
            return None
        m = re.fullmatch(r"x1, x0, #(\d+), lsl #12", rest.strip())
        if name == "add" and m:
            self.x1 = int(m.group(1)) * 4096
            return None
        m = re.fullmatch(r"q(\d+), \[x([01]), #(\d+)\]", rest.strip())
        if name in ("ldr", "str") and m:
            offset = int(m.group(3)) + (self.x1 if m.group(2) == "1" else 0)
            if offset % self.bytes:
                raise Wrong("an offset that is no slot")
            if name == "ldr":
                self.reg[m.group(1)] = self.slot.get(offset // self.bytes, 0)
            else:
                self.slot[offset // self.bytes] = self.rd_arm(m.group(1))
            return self.reg[m.group(1)]
        ops = [re.fullmatch(r"v(\d+)\.16b", o.strip()) for o in rest.split(",")]
        if not all(ops):
            raise Wrong("cannot read the operands")
        d = ops[0].group(1)
        if name == "eor" and len(ops) == 3 and ops[1].group(1) == ops[2].group(1):  # a register with itself: 0, whatever it held
            self.reg[d] = 0
            return 0
        src = [self.rd_arm(o.group(1)) for o in ops[1:]]
        two = {"and": lambda n, m: n & m, "orr": lambda n, m: n | m, "eor": lambda n, m: n ^ m, "bic": lambda n, m: n & ~m, "orn": lambda n, m: n | ~m}
        if name in two and len(src) == 2:
            v = two[name](*src)
        elif name == "not" and len(src) == 1:
            v = ~src[0]
        elif name in ("bsl", "bit", "bif") and len(src) == 2:
            was, (n, m) = self.rd_arm(d), src
            v = (was & n) | (~was & m) if name == "bsl" else (m & n) | (~m & was) if name == "bit" else (m & was) | (~m & n)
        elif name == "eor3" and len(src) == 3:
            v = src[0] ^ src[1] ^ src[2]
        elif name == "bcax" and len(src) == 3:
            v = src[0] ^ (src[1] & ~src[2])
        else:
            raise Wrong("an instruction that sim does not generate")
        self.reg[d] = v & self.mask
        return v & self.mask

    def rd_arm(self, r):
        if r not in self.reg:
            raise Wrong("v%s is read before it is written" % r)
        return self.reg[r]

    def counts(self):
        """wce and the four counts, from the slots of the error bits."""
        K = len(self.error)
        e = []
        for k in range(K):
            slot, name = self.error[k]
            v = self.slot.get(slot, 0)
            if v != self.value(name):
                raise Wrong("error bit %d is not %s, as the head of the listing says" % (k, name))
            e.append(v)
        s, a, carry = e[-1], [], e[-1]  # |e| = (e ^ s) + s, bit by bit
        for k in range(K):
            x = e[k] ^ s
            a.append(x ^ carry)
            carry &= x
        some = 0
        for x in a:
            some |= x
        sum_abs = sum(ones_in(a[k]) << k for k in range(K))
        sum_sq = sum(ones_in(a[i] & a[j]) << (i + j) for i in range(K) for j in range(K))
        wce, worst = 0, self.mask
        for k in reversed(range(K)):
            if worst & a[k]:
                worst &= a[k]
                wce |= 1 << k
        return wce, ones_in(some), sum_abs, sum_sq, ones_in(worst) if wce else 0

    def clauses(self, path):
        """The clauses of the CNF whose variables all have a value here; each must hold."""
        held = 0
        for number, line in enumerate(open(path), 1):
            if line[:1] in ("c", "p") or not line.split():
                continue
            lits = [int(t) for t in line.split() if t != "0"]
            if not all("x%d" % abs(l) in self.env for l in lits):
                continue
            v = 0
            for l in lits:
                v |= self.env["x%d" % abs(l)] ^ (0 if l > 0 else self.mask)
            if v != self.mask:
                raise Wrong("the clause of line %d does not hold on the values of the listing" % number)
            held += 1
        return held

    def lines_of_gates(self, path):
        text = open(path).read().split("\n")
        for first, last, what in self.gates:
            if not 1 <= first <= last <= len(text):
                raise Wrong("gate %s: no lines %d to %d in the file" % (what, first, last))
            if self.source.endswith(".cnf"):
                ok = all(what[1:] in [t.lstrip("-") for t in text[i - 1].split()] for i in (first, last))
            else:
                ok = all(w in re.split(r"[^\w$]+", " ".join(text[first - 1:last])) for w in what.split())
            if not ok:
                raise Wrong("gate %s is not at lines %d to %d of the file" % (what, first, last))

    def assembled(self, path, tmp):
        """The bytes that the GNU assembler makes of the listing, or None without it."""
        if not GNU_AS:
            return None
        o, b = os.path.join(tmp, "l.o"), os.path.join(tmp, "l.bin")
        r = subprocess.run(["as", "-o", o, path], capture_output=True, text=True)
        if r.returncode:
            raise Wrong("the assembler refuses the listing: " + r.stderr.strip().split("\n")[0])
        subprocess.run(["objcopy", "-O", "binary", "-j", ".text", o, b], check=True)
        return open(b, "rb").read()


def gnu_as():
    if not shutil.which("as") or not shutil.which("objcopy"):
        return False
    return "GNU assembler" in subprocess.run(["as", "--version"], capture_output=True, text=True).stdout


GNU_AS = gnu_as()


def main():
    sim = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "sim"))
    done = left_out = failed = clauses = insns = 0
    target = "?"
    with tempfile.TemporaryDirectory() as tmp:
        out_s = os.path.join(tmp, "l.s")
        for line in open(os.path.join(HERE, "expected")):
            if line.startswith("#") or not line.split():
                continue
            want, files = [int(t) for t in line.split()[:5]], line.split()[5:]
            paths = [os.path.join(HERE, "cases", f) for f in files]
            for setting in SETTINGS:
                env = dict(os.environ)
                env.update(s.split("=") for s in setting.split())
                r = subprocess.run([sim, "--asm", out_s] + paths, capture_output=True, text=True, env=env)
                what = "%s sim --asm %s" % (setting, " ".join(files))
                m = re.search(r"inputs (\d+) \((\d+) enumerated\)", r.stdout)
                if r.returncode or not m:
                    print("FAIL: %s: sim did not run: %s" % (what, (r.stderr or r.stdout).strip()[-200:]))
                    failed += 1
                    continue
                free = int(m.group(1)) - int(m.group(2))
                target = re.search(r"^(.*?): \d+ instructions", r.stdout, re.M).group(1)
                try:
                    L = Listing(out_s, files[0])
                    if L.n > MOST:
                        left_out += 1
                        continue
                    got = L.counts()
                    got = [got[0]] + [c << free for c in got[1:]]
                    if got != want:
                        raise Wrong("the error bits of the listing give %s, expected %s" % (got, want))
                    if files[0].endswith(".cnf"):
                        clauses += L.clauses(paths[0])
                    L.lines_of_gates(paths[0])
                    code = L.assembled(out_s, tmp)
                    if code is not None and code != bytes(L.code):
                        raise Wrong("the assembler makes other bytes of the listing than its comments give")
                    done += 1
                    insns += sum(1 for l in L.lines if l.startswith("\t") and " = " in l)
                except Wrong as e:
                    print("FAIL: %s: %s" % (what, e))
                    failed += 1
    if failed:
        print("%d of the listings FAILED (%s)" % (failed, target))
        sys.exit(1)
    how = "their bytes are those the GNU assembler makes" if GNU_AS else "no GNU assembler here, so the bytes were not compared"
    print("%d listings: %d instructions each leave what their comment says, the error bits give the expected counts, %d clauses hold, "
          "the gates are at their lines, %s; %d left out for their size (%s)" % (done, insns, clauses, how, left_out, target))


if __name__ == "__main__":
    main()
