#!/bin/sh
# Copyright (c) 2026 S Ramprasath
# Distributed under the Boost Software License, Version 1.0 (see the file LICENSE).
# SPDX-License-Identifier: BSL-1.0
# Runs sim on NVIDIA GPUs (SIM_GPU) on every test case, under each setting.
#
#   sh gpu.sh [<sim>]        the default is ../sim
#
# It needs a GPU and its driver (libcuda.so.1): with neither it tests nothing,
# and fails. The cases and their counts are those of the file expected, as in
# run.sh. A case of more than 64 error bits must be refused.
#
# ptxas, the compiler of the driver, has given wrong kernels above level 0.
# sim compares each such kernel with that of level 0 and leaves it where they
# differ. Such a run has the right counts and passes: the runs are counted, and
# reported at the end as a fault of the compiler.
SIM=${1:-../sim}
case $SIM in /*) ;; *) SIM=$PWD/$SIM ;; esac
cd "$(dirname "$0")" || exit 1
[ -x "$SIM" ] || { echo "gpu.sh: no program $SIM"; exit 1; }
# without the driver's store of compiled kernels, so that each run compiles its own
export CUDA_CACHE_DISABLE=1

# more GPUs than any machine has: sim takes those that there are
probe=$(SIM_GPU=64 "$SIM" cases/small08.cnf 2>&1) || {
	echo "gpu.sh: sim does not run on a GPU here, so nothing was tested"
	printf '%s\n' "$probe" | tail -n 1 | sed 's/^/      /'
	exit 1
}
have=$(printf '%s\n' "$probe" | sed -n 's/^GPU: \([0-9]*\) x .*/\1/p')
name=$(printf '%s\n' "$probe" | sed -n 's/^GPU: [0-9]* x \(.*\): [0-9]* lop3 .*/\1/p')
[ "${have:-0}" -ge 1 ] || { echo "gpu.sh: sim did not say which GPUs it ran on"; printf '%s\n' "$probe"; exit 1; }

runs=0 cases=0 refused=0 failed=0 optimised=0 left=0
fail() {
	failed=$((failed + 1))
	echo "FAIL: $1"
	shift
	for line in "$@"; do echo "      $line"; done
}

while read -r wce nonzero sum_abs sum_sq wce_count files; do
	case $wce in '#'* | '') continue ;; esac
	cases=$((cases + 1))
	paths=
	for f in $files; do paths="$paths cases/$f"; done
	wide=0
	for setting in "SIM_GPU=1" "SIM_GPU=2" "SIM_GPU=1 SIM_GPU_WAIT=1" "SIM_GPU=2 SIM_GPU_WAIT=1 SIM_GPU_LOOP=0" \
		"SIM_GPU=1 SIM_GPU_OPT=0 SIM_GPU_LOOP=1" "SIM_GPU=1 SIM_GPU_OPT=1 SIM_GPU_WAIT=1 SIM_GPU_LOOP=6"; do
		runs=$((runs + 1))
		out=$(env $setting "$SIM" $paths 2>&1)
		status=$?
		bits=$(printf '%s\n' "$out" | sed -n '1s/.* error bits \([0-9]*\),.*/\1/p')
		if [ "${bits:-0}" -gt 64 ]; then
			wide=1
			if [ $status -ne 1 ] || ! printf '%s\n' "$out" | grep -q -F "SIM_GPU: at most 64 error bits"; then
				fail "$setting sim$paths" "expected: exit status 1 and \"SIM_GPU: at most 64 error bits\", for $bits error bits" \
					"sim gave: exit status $status" "$(printf '%s\n' "$out" | tail -n 2)"
			fi
			continue
		fi
		got=$(printf '%s\n' "$out" | awk '$1 == "wce" { w = $2 } $1 == "counts:" { print w, $3, $5, $7, $9 }')
		if [ $status -ne 0 ] || [ "$got" != "$wce $nonzero $sum_abs $sum_sq $wce_count" ]; then
			fail "$setting sim$paths" "expected: $wce $nonzero $sum_abs $sum_sq $wce_count" \
				"sim gave: $got (exit status $status)" "$(printf '%s\n' "$out" | tail -n 2)"
		fi
		case $out in *"the kernel compiled at level "[1-9]*) optimised=$((optimised + 1)) ;; esac
		case $out in *"so level 0 runs"*)
			left=$((left + 1))
			faults="$faults
$(printf '%s\n' "$out" | sed -n "s|^SIM_GPU: \(.*\), so level 0 runs\$|      $setting sim$paths: \1|p")" ;;
		esac
	done
	refused=$((refused + wide))
done < expected

# The settings above must have reached what they are for.
[ $optimised -gt 0 ] ||
	fail "SIM_GPU_WAIT=1" "no run was with a kernel compiled above level 0, so none was tested"
[ $refused -gt 0 ] ||
	fail "the cases of expected" "none has more than 64 error bits, so the refusal was not tested"
SIM_GPU=1 SIM_GPU_OPT=0 "$SIM" cases/mult8.cnf 2>&1 | grep -q 'the kernel compiled at level 0$' ||
	fail "SIM_GPU=1 SIM_GPU_OPT=0 sim cases/mult8.cnf" "the kernel was not that of level 0"
SIM_GPU=1 SIM_GPU_LOOP=0 "$SIM" cases/mult8.cnf 2>&1 | grep -q ', 1 words a thread' ||
	fail "SIM_GPU=1 SIM_GPU_LOOP=0 sim cases/mult8.cnf" "a thread did not take one word"
SIM_GPU=1 SIM_GPU_LOOP=6 "$SIM" cases/mult8.cnf 2>&1 | grep -q ', 64 words a thread' ||
	fail "SIM_GPU=1 SIM_GPU_LOOP=6 sim cases/mult8.cnf" "a thread did not take 64 words"
if [ "$have" -ge 2 ]; then
	SIM_GPU=2 "$SIM" cases/mult8.cnf 2>&1 | grep -q '^GPU: 2 x ' ||
		fail "SIM_GPU=2 sim cases/mult8.cnf" "the run was not on 2 GPUs"
fi

# SIM_GPU_PTX keeps the kernel, and --asm, which writes the code of the CPU, is refused
ptx=$(mktemp) || exit 1
SIM_GPU=1 SIM_GPU_PTX="$ptx" "$SIM" cases/mult8.cnf > /dev/null 2>&1
grep -q 'lop3' "$ptx" || fail "SIM_GPU=1 SIM_GPU_PTX=<file> sim cases/mult8.cnf" "the file has no kernel"
out=$(SIM_GPU=1 "$SIM" --asm "$ptx" cases/mult8.cnf 2>&1)
status=$?
if [ $status -ne 1 ] || ! printf '%s\n' "$out" | grep -q -F "not with SIM_GPU"; then
	fail "SIM_GPU=1 sim --asm <file> cases/mult8.cnf" "expected: exit status 1 and a message with \"not with SIM_GPU\"" \
		"sim gave: exit status $status" "$out"
fi
rm -f "$ptx"

on="$have x $name"
if [ $failed -ne 0 ]; then
	echo "$failed of the runs FAILED ($on)"
	exit 1
fi
echo "$runs runs of $cases cases, $refused of them refused for more than 64 error bits, all as expected ($on)"
if [ $left -ne 0 ]; then
	echo "ptxas: in $left runs sim left the kernel of the level asked for, and ran that of level 0:$faults" | sed '/^$/d'
fi
