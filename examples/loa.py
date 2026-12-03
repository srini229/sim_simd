#!/usr/bin/env python3
# Copyright (c) 2026 S Ramprasath
# Distributed under the Boost Software License, Version 1.0 (see the file LICENSE).
# SPDX-License-Identifier: BSL-1.0
"""The error miter of an n-bit adder and its lower-part OR adder, as Verilog.

usage: loa.py <n> <k> > miter.v

The exact adder is a ripple-carry adder. In the approximate one, the k low
bits of the sum are a[i] | b[i], and the carry into bit k is
a[k-1] & b[k-1]. The output is e = exact - approximate in two's complement,
n + 2 bits, e[n+1] the sign. The cells are those of gates.genlib.
"""
import sys

n, k = int(sys.argv[1]), int(sys.argv[2])
assert 1 <= k < n
out = []


def cell(kind, name, **pins):
    out.append(f"  {kind:4} {name} (" + ", ".join(f".{p}({w})" for p, w in pins.items()) + ");")


out.append(f"// Error miter of a {n}-bit adder and its lower-part OR adder ({k} low bits):")
out.append(f"// e = (a + b) - loa(a, b) in two's complement, e[{n + 1}] the sign. Written by loa.py {n} {k}.")
out.append(f"module add{n}_miter (a, b, e);")
out.append(f"  input [{n - 1}:0] a, b;")
out.append(f"  output [{n + 1}:0] e;")
out.append(f"  wire [{n}:0] s, t, nt;  // the exact sum, the approximate sum and its complement")
out.append(f"  wire [{n}:1] c, d;      // the carries of the two adders")
out.append(f"  wire [{n + 1}:1] x;      // the carries of the subtraction")
out.append("  // the exact adder")
cell("xor2", "s0", a="a[0]", b="b[0]", O="s[0]")
cell("and2", "c1", a="a[0]", b="b[0]", O="c[1]")
for i in range(1, n):
    cell("xor3", f"s{i}", a=f"a[{i}]", b=f"b[{i}]", c=f"c[{i}]", O=f"s[{i}]")
    cell("maj3", f"c{i + 1}", a=f"a[{i}]", b=f"b[{i}]", c=f"c[{i}]", O=f"c[{i + 1}]")
out.append(f"  assign s[{n}] = c[{n}];")
out.append("  // the approximate adder")
for i in range(k):
    cell("or2", f"t{i}", a=f"a[{i}]", b=f"b[{i}]", O=f"t[{i}]")
cell("and2", f"d{k}", a=f"a[{k - 1}]", b=f"b[{k - 1}]", O=f"d[{k}]")
for i in range(k, n):
    cell("xor3", f"t{i}", a=f"a[{i}]", b=f"b[{i}]", c=f"d[{i}]", O=f"t[{i}]")
    cell("maj3", f"d{i + 1}", a=f"a[{i}]", b=f"b[{i}]", c=f"d[{i}]", O=f"d[{i + 1}]")
out.append(f"  assign t[{n}] = d[{n}];")
out.append("  // e = s - t = s + ~t + 1")
for i in range(n + 1):
    cell("inv", f"n{i}", a=f"t[{i}]", O=f"nt[{i}]")
    carry = "1'b1" if i == 0 else f"x[{i}]"
    cell("xor3", f"e{i}", a=f"s[{i}]", b=f"nt[{i}]", c=carry, O=f"e[{i}]")
    cell("maj3", f"x{i + 1}", a=f"s[{i}]", b=f"nt[{i}]", c=carry, O=f"x[{i + 1}]")
cell("inv", f"e{n + 1}", a=f"x[{n + 1}]", O=f"e[{n + 1}]")
out.append("endmodule")
print("\n".join(out))
