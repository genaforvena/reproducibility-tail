#!/usr/bin/env bash
# Paper-based implementation of Hämäläinen (2014), Sections 1 and 2.
set -euo pipefail
ID=hamalainen2014-fisher-ub1-n1000
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
W="/mnt/mishe-scratch/reproducibility-tail/$ID"
rm -rf "$W"
mkdir -p "$E" "$W/impl"
cp "$here/impl/ub1.py" "$W/impl/ub1.py"
cd "$root"
echo "paper=Hämäläinen (2014), Sections 1 and 2; Table 2, setting 1"
echo "basis=reimplemented; arXiv source archive contains TeX and figures, no runnable code"
echo "python=$(python3 --version 2>&1)"
echo "sandbox=tools/sandbox.sh; CPU=200%; memory=3G; wall=3600s; no network"
for pass in 1 2; do
  tools/sandbox.sh "$ID" -- python3 "/work/impl/ub1.py" > "$E/pass${pass}.log" 2>&1
done
V1="$(awk '/^VALUE / {print $3}' "$E/pass1.log")"
V2="$(awk '/^VALUE / {print $3}' "$E/pass2.log")"
test -n "$V1" && test "$V1" = "$V2"
cat "$E/pass1.log"
printf 'VALUE ub1_n1000_mxa269 %s\n' "$V1"
