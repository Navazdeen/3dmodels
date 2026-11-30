#!/usr/bin/env bash
# Run all assembly checks for every pose and tool; exit 1 on any failure.
# Usage: bash check.sh   (from this folder)
cd "$(dirname "$0")"
S=../../common/skills/openscad/scripts
out=$(${PY:-$([ -x ~/umote/.venv/bin/python ] && echo ~/umote/.venv/bin/python || echo python3)} $S/asm.py ups_bezel.scad --check --clash --brief "$@" 2>&1); rc=$?
echo "$out"
if [ $rc -ne 0 ] || echo "$out" | grep -q "Traceback" || echo "$out" | grep -qE "CHECK (FAIL|\?)|[1-9][0-9]* FAIL|ERROR|NOT WATERTIGHT|NON-MANIFOLD|EMPTY|[1-9][0-9]* overlapping|Assertion|PIECES"; then
  echo "check.sh: FAIL"; exit 1; fi
python3 test_catches.py bezel && python3 test_catches.py fit_frame && python3 test_assembly.py && python3 test_measurements.py || { echo "check.sh: FAIL"; exit 1; }
echo "check.sh: PASS"
