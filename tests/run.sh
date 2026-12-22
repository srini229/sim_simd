#!/bin/sh
# Copyright (c) 2026 S Ramprasath
# Distributed under the Boost Software License, Version 1.0 (see the file LICENSE).
# SPDX-License-Identifier: BSL-1.0
# Runs sim on every test case, under each setting, and on the bad inputs.
#
#   sh run.sh [<sim>]        the default is ../sim
#
# The file expected lists the cases: the worst-case error and the four counts
# that sim must print, then the files. bad/expected lists inputs that sim must
# refuse: the files, then a part of the message it must give.
SIM=${1:-../sim}
case $SIM in /*) ;; *) SIM=$PWD/$SIM ;; esac
cd "$(dirname "$0")" || exit 1
[ -x "$SIM" ] || { echo "run.sh: no program $SIM"; exit 1; }

runs=0 cases=0 bad=0 failed=0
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
	for setting in "" "SIM_CACHE=0" "SIM_CACHE_MB=0" "SIM_CACHE_MB=0.01" "SIM_THREADS=2" \
		"SIM_THREADS=3 SIM_CACHE=0" "SIM_THREADS=64" "SIM_CACHE_SCHEDULE=2" "SIM_INSIDE=-1" \
		"SIM_INSIDE=3 SIM_THREADS=2" "SIM_PAIRS=0" "SIM_PAIRS=2 SIM_THREADS=2"; do
		runs=$((runs + 1))
		out=$(env $setting "$SIM" $paths 2>&1)
		status=$?
		got=$(printf '%s\n' "$out" | awk '$1 == "wce" { w = $2 } $1 == "counts:" { print w, $3, $5, $7, $9 }')
		if [ $status -ne 0 ] || [ "$got" != "$wce $nonzero $sum_abs $sum_sq $wce_count" ]; then
			fail "$setting sim$paths" "expected: $wce $nonzero $sum_abs $sum_sq $wce_count" \
				"sim gave: $got (exit status $status)" "$(printf '%s\n' "$out" | tail -n 2)"
		fi
	done
done < expected

# An input that sim cannot read: a message and exit status 1, never a crash.
while IFS='|' read -r files message; do
	case $files in '#'* | '') continue ;; esac
	bad=$((bad + 1))
	[ "$files" = - ] && files=
	out=$(cd bad && "$SIM" $files 2>&1)
	status=$?
	if [ $status -ne 1 ] || ! printf '%s\n' "$out" | grep -q -F -e "$message"; then
		fail "sim $files (in bad/)" "expected: exit status 1 and a message with \"$message\"" "sim gave: exit status $status" "$out"
	fi
done < bad/expected

# The settings above must have reached what they are for.
"$SIM" cases/cones.cnf | grep -q ' [1-9][0-9]* of them with tables' ||
	fail "sim cases/cones.cnf" "the schedule took no table, so no table was tested"
SIM_THREADS=3 "$SIM" cases/cones.cnf | grep -q 'on 3 threads' ||
	fail "SIM_THREADS=3 sim cases/cones.cnf" "the run was not on 3 threads"
SIM_INSIDE=-1 "$SIM" cases/mult8.cnf | grep -q '^inside a register: .* trial' ||
	fail "SIM_INSIDE=-1 sim cases/mult8.cnf" "there was no trial of the inputs inside a register"
SIM_INSIDE=3 "$SIM" cases/mult8.cnf | grep -q '^inside a register: inputs 3 to ' ||
	fail "SIM_INSIDE=3 sim cases/mult8.cnf" "the inputs inside a register were not those from input 3"
"$SIM" cases/free_counted.cnf | grep -q '^inputs 76 (6 enumerated)' ||
	fail "sim cases/free_counted.cnf" "the free inputs were not left out"

target=$("$SIM" cases/small08.cnf 2>/dev/null | sed -n 's/^\([^:]*\): [0-9]* instructions.*/\1/p')
target=${target:-sim did not run}
if [ $failed -ne 0 ]; then
	echo "$failed of the runs FAILED ($target)"
	exit 1
fi
echo "$runs runs of $cases cases and $bad bad inputs, all as expected ($target)"
