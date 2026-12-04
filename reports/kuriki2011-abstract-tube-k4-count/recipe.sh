#!/usr/bin/env bash
# Exact Fourier–Motzkin implementation of Kuriki et al. (2011), Sections 2–4.
set -euo pipefail
ID=kuriki2011-abstract-tube-k4-count
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
W="/mnt/mishe-scratch/reproducibility-tail/$ID"
rm -rf "$W"
mkdir -p "$E" "$W/impl"
cp "$here/impl/abstract_tube.py" "$W/impl/abstract_tube.py"
cd "$root"
printf 'paper=Kuriki et al. (2011), Sections 2–4; Section 4 Table 4, k=4 equal variances\n'
printf 'basis=reimplemented; arXiv source archive has manuscript/figures but no executable R prototype\n'
for pass in 1 2; do
  tools/sandbox.sh "$ID" -- python3 /work/impl/abstract_tube.py > "$E/pass${pass}.log" 2>&1
done
V1="$(awk '/^VALUE / {print $3}' "$E/pass1.log")"
V2="$(awk '/^VALUE / {print $3}' "$E/pass2.log")"
test -n "$V1" && test "$V1" = "$V2"
PYVER="$(tools/sandbox.sh "$ID" -- python3 --version 2>&1)"
printf 'environment pins: %s\n' "$PYVER"
printf '%s\n' 'sandbox=tools/sandbox.sh; CPU=200%; memory=3G; wall=3600s; no network during runs'
cat "$E/pass1.log"
printf 'VALUE abstract_tube_terms_k4 %s\n' "$V1"
