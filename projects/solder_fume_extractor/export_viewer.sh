#!/usr/bin/env bash
# Light assembled pieces for the viewer (stl/asm/): coarse threads ($tq) keep viewer.html small.
set -euo pipefail
cd "$(dirname "$0")"; mkdir -p stl/asm logs
L="base lid arm_r wire_cover arm_l head grill axles knobs screws b_fan b_fan_hub b_pad b_magnets b_cells b_bms b_charger b_mt3608 b_pwm b_pwm_knob wires"
printf "%s\n" $L | xargs -P 8 -I{} sh -c 'openscad -D "\$tq=0.35" -D "\$fn=40" -D "PART=\"asm_{}\"" -o stl/asm/asm_{}.stl fume_extractor.scad > logs/asm_{}.log 2>&1 || echo "export FAIL {}"'
echo exported
