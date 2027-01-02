#!/usr/bin/env bash
# Rebuilds and reruns the record for debuyl2009-vlasov-hmf-table1
# (arXiv:0905.3647, Vlasov-HMF semi-Lagrangian solver, Table 1).
#
# No authors' code is released: this is a REIMPLEMENTATION in C of the scheme in
# Section 3 of the paper (impl/hmf_vlasov.c). The paper's Fortran 90 is not available,
# so no original attempt is possible; gfortran is not needed.
# Every compile and run goes through tools/sandbox.sh (read-only root, scratch dir on
# the spare drive, no network). Source is copied into the scratch dir first.
# Claimed value: G512 row, U column of Table 1, max_t |U(t)-U(0)|/U(0) = 2.0e-4.
# Horizon: T = 400, the end of the time axis of the paper's Figures 2-3 (Table 1 does
# not state T). Other resolutions (G64, G128, G256) are run for context only.
set -uo pipefail
ID=debuyl2009-vlasov-hmf-table1
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.txt}"
mkdir -p "$E" "$SCR/src"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== copy source into scratch (reimplementation, impl/hmf_vlasov.c)"
cp "$here/impl/hmf_vlasov.c" "$SCR/src/hmf_vlasov.c"
sha256sum "$SCR/src/hmf_vlasov.c" | tee "$E/source-sha256.txt"

echo "== build in sandbox: gcc $(gcc -dumpfullversion 2>/dev/null), -O2, no fast-math"
tools/sandbox.sh "$ID" -- sh -c 'cd /work && gcc --version | sed -n 1p && gcc -O2 -std=gnu11 -o /work/hmf /work/src/hmf_vlasov.c -lm 2>&1; echo build_exit=$?' | tee "$E/build.txt"
grep -q "build_exit=0" "$E/build.txt" || { echo "build failed"; exit 1; }

echo "== runs: T=400, dt=0.1, eps=1e-4, U=0.51 (G64, G128, G256, G512)"
tools/sandbox.sh "$ID" -- sh -c 'cd /work && for N in 64 128 256 512; do ./hmf $N 0.1 400 1e-4 0.51 /work/run-G$N.csv > /work/run-G$N.txt 2>&1; echo "G$N exit=$?"; done'
for N in 64 128 256 512; do
  cp "$SCR/run-G$N.txt" "$E/run-G$N.txt" && cp "$SCR/run-G$N.csv" "$E/run-G$N.csv"
  echo "-- G$N:"; cat "$E/run-G$N.txt"
done

echo "== claimed value (G512)"
v512=$(sed -n 's/^VALUE .* \(\S*\)$/\1/p' "$E/run-G512.txt")
echo "VALUE HMF Vlasov run G512: max relative energy drift |U(t)-U(0)|/U(0) $v512"
