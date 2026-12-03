#!/usr/bin/env python3
# Copyright (c) 2026 S Ramprasath
# Distributed under the Boost Software License, Version 1.0 (see the file LICENSE).
# SPDX-License-Identifier: BSL-1.0
"""sim on the approximate adders and multipliers of EvoApproxLib
(https://github.com/ehw-fit/evoapproxlib, branch v2022).

usage: evoapprox.py <evoapproxlib directory> [name-substring ...]

For each distinct circuit of the library (its Verilog, not the PDK45
netlist), the exact adder or multiplier of the same ports is written,
both go through yosys to BLIF, miter.py builds the error miter and sim
enumerates it. The folders named "signed" have two's complement outputs
(miter.py -s). For adders/8_signed, whose sum wraps, the error is taken
modulo 2^8 (miter.py -m), as the library scores it. One row per circuit
goes to OUT (default evoapprox.csv); a circuit already there is not run
again. SIM is the simulator (default: sim next to this repository's
sim.cc), WORK the folder of the miters (default work/evoapprox).
Needs yosys, with its yosys-abc.
"""
import csv
import glob
import os
import re
import subprocess
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SIM = os.environ.get('SIM', os.path.join(ROOT, 'sim'))
MITER = os.path.join(ROOT, 'miter.py')
OUT = os.environ.get('OUT', 'evoapprox.csv')
WORK = os.environ.get('WORK', os.path.join('work', 'evoapprox'))
FIELDS = ['name', 'family', 'status', 'inputs', 'enumerated', 'ands', 'build_s', 'sim_s', 'wce', 'pwce', 'er', 'med', 'mse',
          'nonzero', 'sum_abs', 'sum_sq', 'wce_count']


def circuits(lib):
    """name -> (Verilog, family folder), each circuit once (it can sit in several Pareto subsets)"""
    found = {}
    for v in sorted(glob.glob(os.path.join(lib, '*', '*', 'pareto_*', '*.v'))):
        if not v.endswith('_pdk45.v'):
            found.setdefault(os.path.basename(v)[:-2], (v, os.path.relpath(os.path.dirname(os.path.dirname(v)), lib)))
    return found


def ports(v):
    """the widths of A and B, and the output's name and width, from the module of the file's name"""
    text = open(v).read()
    text = text[text.index('module ' + os.path.basename(v)[:-2]):]
    text = text[:text.index('endmodule')]
    w = {}
    for kind, rng, names in re.findall(r'\b(input|output)\s*(?:wire\s*)?(?:signed\s*)?\[([^:\]]+):0\]\s*(\w+(?:\s*,\s*\w+)*)\s*[;,)]', text):
        for n in names.replace(',', ' ').split():
            w[n if kind == 'input' else 'out:' + n] = eval(rng, {'__builtins__': {}}) + 1
    out = [k for k in w if k.startswith('out:')]
    assert len(out) == 1 and 'A' in w and 'B' in w, w
    return w['A'], w['B'], out[0][4:], w[out[0]]


def blif(verilog, top, out):
    subprocess.run(['yosys', '-q', '-p', f'read_verilog {verilog}; synth -flatten -top {top}; aigmap; write_blif {out}'],
                   check=True, capture_output=True)


def parse(out):
    r = {}
    m = re.search(r'^inputs (\d+) \((\d+) enumerated\), error bits \d+, ANDs (\d+)', out, re.M)
    if m:
        r.update(inputs=m.group(1), enumerated=m.group(2), ands=m.group(3))
    m = re.search(r'^wce (\S+)\s+pwce (\S+)\s+pe (\S+)\s+mae (\S+)\s+mse (\S+)', out, re.M)
    if m:
        r.update(wce=m.group(1), pwce=m.group(2), er=m.group(3), med=m.group(4), mse=m.group(5))
    m = re.search(r'^counts: nonzero (\d+)\s+sum_abs (\d+)\s+sum_sq (\d+)\s+wce_count (\d+)', out, re.M)
    if m:
        r.update(nonzero=m.group(1), sum_abs=m.group(2), sum_sq=m.group(3), wce_count=m.group(4))
    return r


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    lib, only = sys.argv[1], sys.argv[2:]
    found = circuits(lib)
    if not found:
        sys.exit(f'{lib}: no circuits found (the first argument is the evoapproxlib repository, branch v2022)')
    if not os.access(SIM, os.X_OK):
        sys.exit(f'{SIM}: build sim first (make)')
    rows = list(csv.DictReader(open(OUT))) if os.path.exists(OUT) else []
    done = {r['name'] for r in rows}
    # the adders and the small multipliers first
    todo = sorted((n for n in found if n not in done and (not only or any(o in n for o in only))),
                  key=lambda n: (sum(ports(found[n][0])[:2]), n))
    for name in todo:
        v, family = found[name]
        na, nb, oname, no = ports(v)
        signed = '_signed' in family
        work = os.path.join(WORK, name)
        os.makedirs(work, exist_ok=True)
        t0 = time.time()
        sa, sb = ('$signed(A)', '$signed(B)') if signed else ('A', 'B')
        op = '+' if family.startswith('adders') else '*'
        with open(os.path.join(work, 'exact.v'), 'w') as f:
            f.write(f'module exact(A, B, {oname});\n  input [{na - 1}:0] A;\n  input [{nb - 1}:0] B;\n'
                    f'  output [{no - 1}:0] {oname};\n  assign {oname} = {sa} {op} {sb};\nendmodule\n')
        blif(os.path.join(work, 'exact.v'), 'exact', os.path.join(work, 'exact.blif'))
        blif(v, name, os.path.join(work, 'approx.blif'))
        flag = ['-m'] if family == 'adders/8_signed' else ['-s'] if signed else []
        cnf = os.path.join(work, 'miter.cnf')
        subprocess.run([sys.executable, MITER] + flag + [os.path.join(work, 'exact.blif'), os.path.join(work, 'approx.blif'), cnf],
                       check=True, stderr=subprocess.DEVNULL)
        row = {'name': name, 'family': family, 'build_s': f'{time.time() - t0:.3f}'}
        t0 = time.time()
        p = subprocess.run([SIM, cnf], capture_output=True, text=True)
        row['sim_s'] = f'{time.time() - t0:.3f}'
        row.update(parse(p.stdout))
        row['status'] = 'ok' if p.returncode == 0 and 'nonzero' in row else f'failed: {p.stderr.strip()[:80]}'
        rows.append(row)
        print(name, family, row['status'], 'build', row['build_s'], 's, sim', row['sim_s'], 's, ER', row.get('er', '-'), 'WCE',
              row.get('wce', '-'), flush=True)
        with open(OUT, 'w', newline='') as f:
            w = csv.DictWriter(f, fieldnames=FIELDS)
            w.writeheader()
            w.writerows(rows)
    ok = [r for r in rows if r['status'] == 'ok']
    print(f'{len(ok)} circuits simulated, {len(rows) - len(ok)} failed; building {sum(float(r["build_s"]) for r in rows):.1f} s, '
          f'sim {sum(float(r["sim_s"]) for r in ok):.1f} s; rows in {OUT}')


if __name__ == '__main__':
    main()
