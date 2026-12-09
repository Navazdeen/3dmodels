#!/usr/bin/env bash
# Stage one version and upload it to copyparty, checking each file by downloading it back.
# Usage: solder_fume_extractor/release.sh 1.0   ->  release/v1.0/  ->  /stl/solder_fume_extractor/v1.0/
# Layout follows the other projects on the server (ups_charge_indicator/v1.x/: PRINT.txt, SHA256SUMS.txt, STLs, zip).
set -euo pipefail
V="$1"
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HERE/release/v$V"; mkdir -p "$OUT"
URL="${URL:-http://192.168.31.9:3923/stl/solder_fume_extractor/v$V/}"
[ -n "${CPP_PW:-}" ] || CPP_PW="$(head -n1 "$HOME/umote/.secret" | tr -d '\r\n')"   # same login as the walkie/umote scripts

PY="${PY:-$HOME/miniconda3/envs/walkie-case/bin/python}"
# gate: nothing is published unless every part fits every other (stl/fit/ from ./export_fit.sh)
"$PY" -W ignore "$HERE/fit_check.py" 0.5 || { echo "fit check failed: not publishing"; exit 1; }
"$PY" -W ignore "$HERE/../../common/tools/validate_stl.py" "$HERE"/stl/{head,grill,axle,knob,arm_r,wire_cover,arm_l,base,lid,screw}.stl | grep -q FAIL && { echo "validate_stl FAIL: not publishing"; exit 1; }
# every print STL must print without supports: nothing floating, no flat ledge over 3 mm
"$PY" -W ignore "$HERE/../../common/tools/support_check.py" "$HERE"/stl/{thread_test,wire_cover_test,head,grill,axle,knob,arm_r,wire_cover,arm_l,base,lid,screw}.stl > /dev/null || { echo "support check FAIL: not publishing"; exit 1; }
"$PY" "$HERE/viewer/build_viewer.py" "v$V"

PARTS="thread_test wire_cover_test head grill axle knob arm_r wire_cover arm_l base lid screw"
for p in $PARTS; do cp "$HERE/stl/$p.stl" "$OUT/"; done
sed "s/ v1\.0 / v$V /" "$HERE/PRINT.txt" > "$OUT/PRINT.txt"
[ -f "$HERE/viewer.html" ] && cp "$HERE/viewer.html" "$OUT/"
(cd "$OUT" && rm -f "solder_fume_extractor_v$V.zip" && python3 -c "
import zipfile,glob,sys
z=zipfile.ZipFile('solder_fume_extractor_v$V.zip','w',zipfile.ZIP_DEFLATED)
[z.write(f) for f in sorted(glob.glob('*.stl')+glob.glob('*.txt')+glob.glob('*.html')) if f!='SHA256SUMS.txt']
z.write('$HERE/fume_extractor.scad','fume_extractor.scad'); z.write('$HERE/threads.scad','threads.scad'); z.write('$HERE/thread_test.scad','thread_test.scad')")
(cd "$OUT" && sha256sum *.stl PRINT.txt *.zip $(ls viewer.html 2>/dev/null) > SHA256SUMS.txt)
echo "staged $OUT"

cd "$OUT"
for f in $(awk '{print $2}' SHA256SUMS.txt) SHA256SUMS.txt; do
  # copyparty keeps the old file and saves a renamed copy on PUT, so delete first, then upload
  curl -sk -o /dev/null -X POST -H "PW: $CPP_PW" "${URL}${f}?delete"
  curl -skf -o /dev/null -H "PW: $CPP_PW" -T "$f" "${URL}${f}" || { echo "upload failed: $f"; exit 1; }
  a=$(sha256sum "$f" | cut -d' ' -f1); b=$(curl -skf -H "PW: $CPP_PW" "${URL}${f}" | sha256sum | cut -d' ' -f1)
  [ "$a" = "$b" ] || { echo "checksum differs: $f"; exit 1; }
  echo "ok $a  $f"
done
echo "uploaded to $URL"
