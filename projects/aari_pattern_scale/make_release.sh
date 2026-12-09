#!/usr/bin/env bash
# Build release/<version>/ : chosen STLs, viewer, print notes, zip, SHA256SUMS.txt.
# Usage: bash make_release.sh v0.1 coupon mesh_ring mesh_wheel
#        bash make_release.sh v1.0 scale ring wheel30 wheel36 wheel40 wheel45 wheel52 coupon
set -euo pipefail
VER="${1:?usage: $0 <version> <part> [part ...]}"; shift
[[ "$VER" =~ ^v[0-9]+(\.[0-9]+)*$ ]] || { echo "invalid version '$VER' (expected e.g. v1.0)"; exit 2; }
for p in "$@"; do [[ "$p" =~ ^[a-z0-9_]+$ ]] || { echo "invalid part name '$p'"; exit 2; }; done
[ $# -gt 0 ] || { echo "name at least one part"; exit 1; }
cd "$(dirname "$0")"
grep -q '^MEASURED = true;' params.scad || { echo "params.scad: MEASURED is false, refusing to release"; exit 1; }
bash build.sh > /dev/null || { echo "build.sh failed: not releasing"; exit 1; }
D="release/$VER"; rm -rf "$D"; mkdir -p "$D"
files=()
for p in "$@"; do cp "stl/$p.stl" "$D/"; files+=("$p.stl"); done
python3 - "$D/viewer.html" "${files[@]}" <<'PYEOF'
import sys, json
out, parts = sys.argv[1], sys.argv[2:]
html = open("viewer.html").read().replace("__PARTS__", json.dumps(parts))
open(out, "w").write(html)
PYEOF
cp PRINT.txt "$D/"
cd "$D"
files+=(viewer.html PRINT.txt)
python3 -c 'import sys, zipfile
with zipfile.ZipFile(sys.argv[1], "w", zipfile.ZIP_DEFLATED) as z:
    [z.write(f) for f in sys.argv[2:]]' "aari_pattern_scale_$VER.zip" "${files[@]}"
sha256sum "${files[@]}" "aari_pattern_scale_$VER.zip" > SHA256SUMS.txt
ls -la
