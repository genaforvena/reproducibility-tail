#!/usr/bin/env bash
# Rebuilds and reruns the record for schwartz2012-bessel-k0-table1a
# (arXiv:1209.1547, C. Schwartz, "Numerical Calculation of Bessel Functions", Table 1a).
#
# No archive is linked; the paper prints a C listing in Appendix B. This is a
# REIMPLEMENTATION written from the listing's structure (impl/schwartz_k0.c), with
# nu and z taken from argv. Build and run go through tools/sandbox.sh.
# Claimed value: K_0(1.0) at h = 1/8 (1/h = 8 row, z = 1.0 column of Table 1a, x10).
set -uo pipefail
ID=schwartz2012-bessel-k0-table1a
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.txt}"
mkdir -p "$E" "$SCR/src"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== copy source into scratch (reimplementation, impl/schwartz_k0.c)"
cp "$here/impl/schwartz_k0.c" "$SCR/src/schwartz_k0.c"
sha256sum "$SCR/src/schwartz_k0.c" | tee "$E/source-sha256.txt"

echo "== build in sandbox"
tools/sandbox.sh "$ID" -- sh -c 'cd /work && gcc --version | sed -n 1p && gcc -O2 -std=gnu11 -o /work/k0 /work/src/schwartz_k0.c -lm 2>&1; echo build_exit=$?' | tee "$E/build.txt"
grep -q "build_exit=0" "$E/build.txt" || { echo "build failed"; exit 1; }

echo "== run: nu=0, z=1.0"
tools/sandbox.sh "$ID" -- sh -c 'cd /work && ./k0 0 1.0 > /work/run-z1.txt 2>&1; echo exit=$?'
cp "$SCR/run-z1.txt" "$E/run-z1.txt"
cat "$E/run-z1.txt"

echo "== claimed value (h = 1/8)"
v=$(awk '/^h= 0.125000,/{print $NF}' "$E/run-z1.txt")
echo "VALUE K_0(z = 1.0) at h = 1/8 (Table 1a, last row, column scaled x 10) $v"
