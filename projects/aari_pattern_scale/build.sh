#!/usr/bin/env bash
# Export every part to stl/, run the tests and the printability validator, render previews.
# Usage: bash build.sh        (exit non-zero on any failure)
set -euo pipefail
cd "$(dirname "$0")"
PY="${PY:-$HOME/.venvs/3dmodels/bin/python}"
STACK=../../common/tools/stack_layers.py
mkdir -p stl previews
for p in coupon mesh_ring mesh_wheel; do openscad -q -o "stl/$p.stl" -D "PART=\"$p\"" coupon.scad; done
$PY $STACK scale.scad scale stl/scale.stl
openscad -q -o stl/ring.stl -D 'PART="ring"' gears.scad
for z in 30 36 40 45 52; do $PY $STACK gears.scad "wheel$z" "stl/wheel$z.stl"; done
"$(dirname "$PY")/pytest" tests -q
# validator: memory-capped (big meshes); a FAIL line fails the build
out=$( (ulimit -v 4000000; $PY ../../common/tools/validate_stl.py stl/coupon.stl stl/mesh_ring.stl stl/mesh_wheel.stl \
        stl/scale.stl stl/ring.stl stl/wheel*.stl) )
echo "$out" | grep -E '^=='
if echo "$out" | grep -q 'FAIL'; then echo "validator FAIL"; exit 1; fi
(ulimit -v 4000000; $PY ../../common/tools/render_views.py --stl stl/scale.stl:#d9cfb8 previews/scale.png \
    --views "90,0;40,-35" --title "Aari pattern scale" --size 1200 >/dev/null)
echo "build ok"
