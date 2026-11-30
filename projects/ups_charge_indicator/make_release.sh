#!/usr/bin/env bash
# Build release/<version>/ from the current model: STLs, viewer, print notes, zip, SHA256SUMS.txt.
# Usage: bash make_release.sh v1.0
set -euo pipefail
VER="${1:?usage: $0 <version, e.g. v1.0>}"
cd "$(dirname "$0")"
PY=${PY:-$([ -x ~/umote/.venv/bin/python ] && echo ~/umote/.venv/bin/python || echo python3)}
bash check.sh > /dev/null || { echo "check.sh failed: not releasing"; exit 1; }
$PY ../../common/skills/openscad/scripts/asm.py ups_bezel.scad --print --html --title "UPS charge-indicator bezel $VER" > /dev/null
D="release/$VER"
rm -rf "$D"
mkdir -p "$D"
cp ups_bezel_print/Bezel_snap-on_front_casing.stl "$D/bezel.stl"
cp ups_bezel_print/Fit_frame_print_first.stl "$D/fit_frame.stl"
cp ups_bezel.html "$D/viewer.html"
cat > "$D/PRINT.txt" <<T
UPS charge-indicator bezel $VER (PLA, no supports, 0.2 layers, 3 walls, 20 % infill)
1. fit_frame.stl first (face rim on the bed). Check it snaps onto the board; see README "What the fit frame tells you".
2. bezel.stl (face down on the bed).
Board sizes are photo estimates (+-2 mm); every number is in params.scad.
T
cd "$D"
python3 -c 'import sys, zipfile
with zipfile.ZipFile(sys.argv[1], "w", zipfile.ZIP_DEFLATED) as z:
    [z.write(f) for f in sys.argv[2:]]' "ups_charge_indicator_$VER.zip" bezel.stl fit_frame.stl viewer.html PRINT.txt
sha256sum bezel.stl fit_frame.stl viewer.html PRINT.txt "ups_charge_indicator_$VER.zip" > SHA256SUMS.txt
ls -la
