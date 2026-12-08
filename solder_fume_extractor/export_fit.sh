#!/usr/bin/env bash
# Full-resolution assembled pieces for fit_check.py (stl/fit/). The base takes ~4 min.
set -euo pipefail
cd "$(dirname "$0")"; mkdir -p stl/fit logs
L="base lid arm_r wire_cover arm_l head grill axles knobs screws b_fan b_pad b_magnets b_cells b_bms b_charger b_mt3608 b_pwm b_pwm_knob"
printf "%s\n" $L | xargs -P 8 -I{} sh -c 'openscad -D "PART=\"asm_{}\"" -o stl/fit/asm_{}.stl fume_extractor.scad > logs/fit_{}.log 2>&1 || echo "export FAIL {}"'
echo exported
