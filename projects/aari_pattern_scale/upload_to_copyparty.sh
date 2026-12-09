#!/usr/bin/env bash
# Upload one release folder to copyparty /stl/aari_pattern_scale/<version>/
# (same scheme as ~/umote/release/upload_to_copyparty.sh).
# Usage: bash upload_to_copyparty.sh v1.0              (every file in release/v1.0/)
#        bash upload_to_copyparty.sh v1.0 a.stl b.stl  (only those files)
# Password: first line of ~/umote/.secret, or CPP_PW. Never uploads to the /stl/ root.
set -euo pipefail
grep -q "^MEASURED = true;" "$(dirname "$0")/params.scad" || { echo "MEASURED is false, refusing to upload"; exit 1; }
VER="${1:?usage: $0 <version folder, e.g. v1.0> [file ...]}"; shift
[[ "$VER" =~ ^v[0-9]+(\.[0-9]+)*$ ]] || { echo "invalid version '$VER' (expected e.g. v1.0)"; exit 2; }
for f in "$@"; do [[ "$f" != */* && "$f" != .* ]] || { echo "invalid file name '$f'"; exit 2; }; done
BASE="${CPP_URL:-http://192.168.31.9:3923/stl/aari_pattern_scale/}"
cd "$(dirname "$0")/release/$VER"
URL="${BASE}${VER}/"
[ -n "${CPP_PW:-}" ] || CPP_PW="$(head -n1 ~/umote/.secret | tr -d '\r\n')"
files=("$@"); [ ${#files[@]} -gt 0 ] || files=(*)
bad=0
# copyparty keeps the old file and saves a renamed copy on PUT, so delete first, then upload
for f in "${files[@]}"; do
  [ -f "$f" ] || { echo "skip $f (not a file)"; continue; }
  curl -sk -o /dev/null -X POST -H "PW: $CPP_PW" "${URL}${f}?delete"
  code=$(curl -sk -o /dev/null -w '%{http_code}' -H "PW: $CPP_PW" -T "$f" "${URL}${f}")
  echo "$code  $f"; [[ "$code" == 2* ]] || bad=1
done
# check what's on the server against SHA256SUMS.txt
if [ -f SHA256SUMS.txt ]; then
  while read -r sum f; do
    got=$(curl -sk -H "PW: $CPP_PW" "${URL}${f}" | sha256sum | cut -d' ' -f1)
    if [ "$got" = "$sum" ]; then echo "ok        $f"; else echo "MISMATCH  $f"; bad=1; fi
  done < SHA256SUMS.txt
fi
exit $bad
