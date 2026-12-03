#!/usr/bin/env python3
# Copyright (c) 2026 S Ramprasath
# Distributed under the Boost Software License, Version 1.0 (see the file LICENSE).
# SPDX-License-Identifier: BSL-1.0
"""sim on the benchmark pairs of VACSEM (https://github.com/changmg/VACSEM).

usage: vacsem.py <VACSEM directory> [benchmark ...]

For each exact/approximate pair of a benchmark folder under
Circuit2Cnf/input, miter.py builds the error miter and sim enumerates it.
A pair whose miter keeps more than MAX_INPUTS (default 32) inputs is listed
and skipped. Without benchmark names, the 18 folders that have such pairs
are run. One row per pair goes to OUT (default vacsem.csv); a pair already
there is not run again. SIM is the simulator (default: sim next to this
repository's sim.cc), WORK the folder of the miters (default work/vacsem).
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
OUT = os.environ.get('OUT', 'vacsem.csv')
WORK = os.environ.get('WORK', os.path.join('work', 'vacsem'))
MAX_INPUTS = int(os.environ.get('MAX_INPUTS', '32'))
# the folders with pairs of at most 32 inputs, the smallest first
DEFAULT = ['ctrl', 'dec', 'cavlc', 'int2float', 'mac', 'absdiff', 'add8', 'binsqrd', 'mult8', 'i2c', 'mult10', 'mult12',
           'sin', 'mult15', 'add16', 'buttfly', 'log2', 'mult16-new']
FIELDS = ['bench', 'approx', 'status', 'inputs', 'enumerated', 'ands', 'miter_s', 'sim_s', 'wce', 'pwce', 'er', 'med', 'mse',
          'nonzero', 'sum_abs', 'sum_sq', 'wce_count']


def index(f):
    return int(os.path.basename(f).split('_')[0])


def pairs(folder):
    """(exact, approximate) BLIFs of one benchmark folder: its approximate circuits are <k>_..._err_....blif"""
    approx = sorted(glob.glob(os.path.join(folder, '*_err_*.blif')), key=index)
    exact = [f for f in glob.glob(os.path.join(folder, '*.blif')) if '_err_' not in os.path.basename(f)
             and os.path.basename(f) != 'approx.blif' and not os.path.basename(f).startswith('width_')]
    if len(exact) != 1:
        sys.exit(f'{folder}: {len(exact)} exact circuits, expected one')
    return [(exact[0], a) for a in approx]


def inputs_left(cnf):
    """the inputs of a miter that a clause or an error bit still mentions"""
    inputs, used = [], set()
    for line in open(cnf):
        t = line.split()
        if line.startswith('c input'):
            inputs += map(int, t[2:])
        elif line.startswith('c ') and len(t) == 3 and re.fullmatch(r'e\d+', t[2]):
            used.add(int(t[1]))
        elif line[0] not in 'cp':
            used.update(abs(int(x)) for x in t)
    return sum(v in used for v in inputs)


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
    source = os.path.join(sys.argv[1], 'Circuit2Cnf', 'input')
    if not os.path.isdir(source):
        sys.exit(f'{source}: not a folder (the first argument is the VACSEM repository)')
    if not os.access(SIM, os.X_OK):
        sys.exit(f'{SIM}: build sim first (make)')
    rows = list(csv.DictReader(open(OUT))) if os.path.exists(OUT) else []
    done = {(r['bench'], r['approx']) for r in rows}
    for bench in sys.argv[2:] or DEFAULT:
        for exact, approx in pairs(os.path.join(source, bench)):
            name = os.path.basename(approx)[:-5]
            if (bench, name) in done:
                continue
            os.makedirs(os.path.join(WORK, bench), exist_ok=True)
            cnf = os.path.join(WORK, bench, name + '.cnf')
            row = {'bench': bench, 'approx': name}
            t0 = time.time()
            subprocess.run([sys.executable, MITER, exact, approx, cnf], check=True, stderr=subprocess.DEVNULL)
            row['miter_s'] = f'{time.time() - t0:.3f}'
            left = inputs_left(cnf)
            if left > MAX_INPUTS:
                row.update(status=f'skipped: {left} inputs left', enumerated=left)
            else:
                t0 = time.time()
                p = subprocess.run([SIM, cnf], capture_output=True, text=True)
                row['sim_s'] = f'{time.time() - t0:.3f}'
                row.update(parse(p.stdout))
                row['status'] = 'ok' if p.returncode == 0 and 'nonzero' in row else f'failed: {p.stderr.strip()[:80]}'
            rows.append(row)
            print(bench, name[:40], row['status'], 'inputs', row.get('enumerated', '-'), 'miter', row['miter_s'], 's, sim',
                  row.get('sim_s', '-'), 's, ER', row.get('er', '-'), 'WCE', row.get('wce', '-'), flush=True)
            with open(OUT, 'w', newline='') as f:
                w = csv.DictWriter(f, fieldnames=FIELDS)
                w.writeheader()
                w.writerows(rows)
    ok = [r for r in rows if r['status'] == 'ok']
    print(f'{len(ok)} pairs simulated, {len(rows) - len(ok)} skipped or failed; miters {sum(float(r["miter_s"]) for r in rows):.1f} s, '
          f'sim {sum(float(r["sim_s"]) for r in ok):.1f} s; rows in {OUT}')


if __name__ == '__main__':
    main()
