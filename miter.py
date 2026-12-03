#!/usr/bin/env python3
# Copyright (c) 2026 S Ramprasath
# Distributed under the Boost Software License, Version 1.0 (see the file LICENSE).
# SPDX-License-Identifier: BSL-1.0
# Error miter of an exact and an approximate circuit, as the CNF that sim reads:
# e = {0, exact} - {0, approx} in two's complement, W + 1 bits for W outputs
# (bit i is the i-th output of the exact circuit, the sign is bit W).
# Both circuits go through ABC (strash) to and-inverter graphs; inputs and
# outputs are matched by name. The miter, subtractor included, is one graph
# that ABC fraigs (merging the logic the two circuits share, and error bits
# that are constant) and then rewrites with compress2rs, three passes, before
# its ANDs become Tseitin clauses. Fewer gates make the enumeration faster.
#   -f  fraig only, no rewriting
#   -n  no synthesis at all; the subtractor is written with XOR clauses
#   -s  the outputs are two's complement: e = exact - approx sign-extends both
#   -m  e is the difference modulo 2^W, as W-bit two's complement
# The name of the output file chooses its format: .cnf (or any other) for
# clauses, .v for a gate-level Verilog netlist over and2 and inv, which sim
# reads with examples/gates.genlib, and .aig or .blif for ABC's own formats.
# The circuit formats need the synthesis (no -n).
# Needs ABC as yosys-abc (or ABC=<command>). A mapped BLIF (.gate lines) also
# needs its cell library: GENLIB=<file.genlib>.
# usage: miter.py [-n | -f] [-s | -m] <exact.blif> <approx.blif> <out.cnf | out.v | out.aig | out.blif>
import os
import shutil
import subprocess
import sys
import tempfile
import time

ABC = os.environ.get('ABC', 'yosys-abc')
GENLIB = os.environ.get('GENLIB', '')  # the cell library of a mapped BLIF (.gate lines)


def read_aig(blif, tmp, script='strash'):
    """inputs, outputs (name lists), ands [(lhs, rhs0, rhs1)] and output literals of the strashed AIG"""
    aig = os.path.join(tmp, os.path.basename(blif) + '.out.aig')
    read = 'read_aiger' if blif.endswith('.aig') else 'read_blif'
    if read == 'read_blif' and '\n.gate ' in open(blif).read():
        assert GENLIB, f'{blif} is a mapped netlist: give its cell library as GENLIB=<file.genlib>'
        read = f'read_genlib {GENLIB}; read_blif'
    subprocess.run([ABC, '-q', f'{read} {blif}; {script}; write_aiger -s {aig}'], check=True,
                   stdout=subprocess.DEVNULL)
    data = open(aig, 'rb').read()
    eol = data.index(b'\n')
    m, i, l, o, a = map(int, data[:eol].split()[1:6])
    assert l == 0
    pos = eol + 1
    outs = []
    for _ in range(o):
        e = data.index(b'\n', pos)
        outs.append(int(data[pos:e]))
        pos = e + 1

    def num():
        nonlocal pos
        x, sh = 0, 0
        while True:
            b = data[pos]
            pos += 1
            x |= (b & 0x7F) << sh
            sh += 7
            if not b & 0x80:
                return x

    ands = []
    for k in range(a):
        lhs = 2 * (i + 1 + k)
        r0 = lhs - num()
        r1 = r0 - num()
        ands.append((lhs, r0, r1))
    names = {'i': [None] * i, 'o': [None] * o}
    for line in data[pos:].decode(errors='replace').splitlines():
        if line == 'c':
            break
        if line[:1] in 'io' and ' ' in line:
            idx, name = line.split(' ', 1)
            names[idx[0]][int(idx[1:])] = name
    return names['i'], names['o'], ands, outs


def blif_ports(blif):
    """the .inputs and .outputs names in file order"""
    text = open(blif).read().replace('\\\n', ' ')
    ins, outs = [], []
    for line in text.splitlines():
        if line.startswith('.inputs'):
            ins += line.split()[1:]
        elif line.startswith('.outputs'):
            outs += line.split()[1:]
    return ins, outs


# compress2rs as abc.rc defines it (an alias, not an ABC command), with the aliases in it spelt out
COMPRESS2RS = ('balance -l; resub -K 6 -l; rewrite -l; resub -K 6 -N 2 -l; refactor -l; resub -K 8 -l; balance -l; resub -K 8 -N 2 -l; rewrite -l; '
               'resub -K 10 -l; rewrite -z -l; resub -K 10 -N 2 -l; balance -l; resub -K 12 -l; refactor -z -l; resub -K 12 -N 2 -l; rewrite -z -l; balance -l')
C2RS_MAX_INPUTS = int(os.environ['C2RS_MAX_INPUTS']) if os.environ.get('C2RS_MAX_INPUTS') else None
SYNTH = 'auto' if C2RS_MAX_INPUTS is not None else 'compress2rs'  # -f: 'fraig', -c: 'compress2rs'
HOW = ''  # what fraiged() did, for the info line
SIGNED = False  # -s
MODULAR = False  # -m


def subtract(r, ra, pouts, and_, xor, or_):
    """ripple-borrow subtractor: e_k = r_k ^ ra_k ^ b_k,
    b_{k+1} = (~r_k & ra_k) | (~(r_k ^ ra_k) & b_k); the sign is the last
    borrow, or with SIGNED, bit W of the sign-extended difference"""
    ebits = []
    borrow = None
    for name in pouts:
        p, q = r[name], ra[name]
        d = xor(p, q)
        if borrow is None:
            ebits.append(d)
            borrow = and_(-p, q)
        else:
            ebits.append(xor(d, borrow))
            borrow = or_(and_(-p, q), and_(-d, borrow))
    if MODULAR:
        return ebits  # bit W - 1 is the sign
    if SIGNED:
        return ebits + [xor(d, borrow)]  # the top bits again, d their XOR
    return ebits + [borrow]


def write_verilog(path, pins, ins, ands, outs, title):
    """the synthesised AIG as a netlist of and2 and inv cells (examples/gates.genlib),
    inputs in the order of pins, error bits e[0..W], the sign last"""
    esc = lambda name: name if name.replace('_', 'a').isalnum() and not name[0].isdigit() else f'\\{name} '
    net = {k + 1: esc(name) for k, name in enumerate(ins)}
    for lhs, _, _ in ands:
        net[lhs >> 1] = f'_n{lhs >> 1}'
    cells, wires, inverted = [], [], {}

    def lit(x):
        if x < 2:
            return f"1'b{x}"
        if not x & 1:
            return net[x >> 1]
        if x not in inverted:
            inverted[x] = f'_n{x >> 1}_inv'
            wires.append(inverted[x])
            cells.append(f'  inv  i{x >> 1} (.a({net[x >> 1]}), .O({inverted[x]}));')
        return inverted[x]

    for lhs, r0, r1 in ands:
        wires.append(net[lhs >> 1])
        cells.append(f'  and2 g{lhs >> 1} (.a({lit(r0)}), .b({lit(r1)}), .O({net[lhs >> 1]}));')
    assigns = [f'  assign e[{k}] = {lit(x)};' for k, x in enumerate(outs)]
    with open(path, 'w') as f:
        f.write(f'// {title}\n// e[{len(outs) - 1}] is the sign. Read it with: sim <this file> examples/gates.genlib\n')
        f.write('module miter (' + ', '.join([esc(n) for n in pins] + ['e']) + ');\n')
        f.write(''.join(f'  input {esc(n)};\n' for n in pins))
        f.write(f'  output [{len(outs) - 1}:0] e;\n')
        f.write(''.join(f'  wire {w};\n' for w in wires))
        f.write('\n'.join(cells + assigns) + '\nendmodule\n')


def fraiged(pins, pouts, circuits, tmp):
    """the miter as one AIG (AIGER literals), synthesised by ABC (SYNTH): inputs, ands, error-bit literals"""
    aands = []
    nv = len(pins)
    var_of_input = {name: k + 1 for k, name in enumerate(pins)}

    def and_(p, q):
        nonlocal nv
        nv += 1
        aands.append((2 * nv, p, q))
        return 2 * nv

    neg = lambda x: x ^ 1
    xor = lambda p, q: neg(and_(neg(and_(p, neg(q))), neg(and_(neg(p), q))))
    or_ = lambda p, q: neg(and_(neg(p), neg(q)))
    res = []
    for ins, outs_, ands, olits in circuits:
        lit = {0: 0}
        for k, name in enumerate(ins):
            lit[k + 1] = 2 * var_of_input[name]
        tr = lambda x: lit[x >> 1] ^ (x & 1)
        for lhs, r0, r1 in ands:
            lit[lhs >> 1] = and_(tr(r0), tr(r1))
        res.append({name: tr(x) for name, x in zip(outs_, olits)})
    # the subtractor in AIGER literals, where negation is x ^ 1: subtract()
    # negates with -x, so its and_ maps a negative literal back
    pos = lambda x: neg(-x) if x < 0 else x
    ebits = subtract(res[0], res[1], pouts, lambda p, q: and_(pos(p), pos(q)),
                     lambda p, q: xor(pos(p), pos(q)), lambda p, q: or_(pos(p), pos(q)))
    # binary AIGER: the ANDs are numbered in order after the inputs, each
    # as the deltas lhs - rhs0 and rhs0 - rhs1 (rhs0 >= rhs1) in 7-bit groups
    def delta(x):
        b = bytearray()
        while x >= 0x80:
            b.append(x & 0x7F | 0x80)
            x >>= 7
        b.append(x)
        return b

    aig = os.path.join(tmp, 'miter.aig')
    with open(aig, 'wb') as f:
        f.write(f'aig {nv} {len(pins)} 0 {len(ebits)} {len(aands)}\n'.encode())
        f.write(''.join(f'{e}\n' for e in ebits).encode())
        for l, a, b in aands:
            a, b = max(a, b), min(a, b)
            f.write(delta(l - a) + delta(a - b))
        f.write(''.join(f'i{k} {name}\n' for k, name in enumerate(pins)).encode())
        f.write(''.join(f'o{k} e{k}\n' for k in range(len(ebits))).encode())
    global HOW
    ins, _, ands, outs = read_aig(aig, tmp, 'strash; fraig')
    # the inputs the error bits depend on
    var = {lhs >> 1: (r0 >> 1, r1 >> 1) for lhs, r0, r1 in ands}
    seen, todo = set(), [x >> 1 for x in outs]
    while todo:
        v = todo.pop()
        if v not in seen:
            seen.add(v)
            todo.extend(var.get(v, ()))
    support = sum(1 <= v <= len(ins) for v in seen)
    if SYNTH == 'compress2rs' or SYNTH == 'auto' and support <= C2RS_MAX_INPUTS:
        HOW = f'fraig, compress2rs x3 ({support} inputs in the error bits)'
        shutil.copy(os.path.join(tmp, 'miter.aig.out.aig'), os.path.join(tmp, 'fraiged.aig'))
        ins, _, ands, outs = read_aig(os.path.join(tmp, 'fraiged.aig'), tmp, '; '.join([COMPRESS2RS] * 3))
        shutil.copy(os.path.join(tmp, 'fraiged.aig.out.aig'), os.path.join(tmp, 'miter.aig.out.aig'))
    else:
        HOW = f'fraig ({support} inputs in the error bits)'
    return len(aands), ins, ands, outs


def main():
    args = sys.argv[1:]
    global SIGNED, MODULAR, SYNTH
    synth, SIGNED, MODULAR = '-n' not in args, '-s' in args, '-m' in args
    if '-f' in args:
        SYNTH = 'fraig'
    if '-c' in args:
        SYNTH = 'compress2rs'
    exact, approx, out = [a for a in args if a not in ('-n', '-f', '-c', '-s', '-m')]
    t0 = time.time()
    with tempfile.TemporaryDirectory() as tmp:
        ei, eo, eands, eouts = read_aig(exact, tmp)
        ai, ao, aands, aouts = read_aig(approx, tmp)
        pins, pouts = blif_ports(exact)
        assert sorted(ei) == sorted(ai) == sorted(pins), 'the circuits have different inputs'
        assert sorted(eo) == sorted(ao) == sorted(pouts), 'the circuits have different outputs'
        if synth:
            before, fi, fands, fouts = fraiged(pins, pouts, [(ei, eo, eands, eouts), (ai, ao, aands, aouts)], tmp)
        if out.endswith(('.aig', '.blif', '.v')):
            # the synthesised miter as a circuit, outputs e0..eW (the sign last)
            assert synth, 'a circuit output needs the synthesis (no -n)'
            done = os.path.join(tmp, 'miter.aig.out.aig')
            if out.endswith('.v'):
                write_verilog(out, pins, fi, fands, fouts,
                              f'miter {os.path.basename(exact)} - {os.path.basename(approx)}: {HOW}')
            elif out.endswith('.aig'):
                shutil.copy(done, out)
            else:
                subprocess.run([ABC, '-q', f'read_aiger {done}; write_blif {out}'], check=True, stdout=subprocess.DEVNULL)
            print(f'{HOW}: {before} ANDs -> {len(fands)}, {sum(x < 2 for x in fouts)} constant error bits, '
                  f'{time.time() - t0:.3f} s', file=sys.stderr)
            return
    t_synth = time.time() - t0

    nv = len(pins)
    var_of_input = {name: k + 1 for k, name in enumerate(pins)}  # inputs are variables 1..n, in .inputs order
    clauses = []
    const = None

    def new_var():
        nonlocal nv
        nv += 1
        return nv

    def place(inputs, ands):
        """CNF variables of one AIG; returns literal -> CNF literal"""
        var = {}
        for k, name in enumerate(inputs):
            var[k + 1] = var_of_input[name]

        def lit(x):
            nonlocal const
            if x < 2:
                if const is None:
                    const = new_var()
                    clauses.append([-const])
                return -const if x else const
            v = var[x >> 1]
            return -v if x & 1 else v

        for lhs, r0, r1 in ands:
            x = new_var()
            var[lhs >> 1] = x
            p, q = lit(r0), lit(r1)
            clauses.extend([[-x, p], [-x, q], [x, -p, -q]])
        return lit

    if synth:
        flit = place(fi, fands)
        ebits = [flit(x) for x in fouts]
        info = f'c {HOW}: {before} ANDs -> {len(fands)}, {sum(x < 2 for x in fouts)} constant error bits, {t_synth:.3f} s'
    else:
        elit = place(ei, eands)
        alit = place(ai, aands)
        r = {name: elit(x) for name, x in zip(eo, eouts)}
        ra = {name: alit(x) for name, x in zip(ao, aouts)}

        def xor(p, q):
            x = new_var()
            clauses.extend([[-x, p, q], [-x, -p, -q], [x, -p, q], [x, p, -q]])
            return x

        def and_(p, q):
            x = new_var()
            clauses.extend([[-x, p], [-x, q], [x, -p, -q]])
            return x

        ebits = subtract(r, ra, pouts, and_, xor, lambda p, q: -and_(-p, -q))
        info = f'c not fraiged: {len(eands)} + {len(aands)} ANDs'
    print(info[2:], file=sys.stderr)

    with open(out, 'w') as f:
        f.write(f'c miter {os.path.basename(exact)} - {os.path.basename(approx)}\n{info}\n')
        f.write(f'c n_inputs {len(pins)}\nc n_outputs {len(ebits)}\n')
        f.write('c input_x ' + ' '.join(str(var_of_input[n]) for n in pins) + '\n')
        seen = set()
        for k, v in enumerate(ebits):
            # an error bit is a variable of its own (a negated, constant or repeated literal gets a copy)
            if v < 0 or v == const or v in seen:
                c = new_var()
                clauses.extend([[-c, v], [c, -v]])
                v = c
            seen.add(v)
            f.write(f'c {v} e{k}\n')
        f.write(f'p cnf {nv} {len(clauses)}\n')
        f.write('\n'.join(' '.join(map(str, c)) + ' 0' for c in clauses) + '\n')


if __name__ == '__main__':
    main()
