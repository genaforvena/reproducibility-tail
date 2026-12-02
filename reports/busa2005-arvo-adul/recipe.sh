#!/usr/bin/env bash
# Reimplementation of the ARVO three-sphere union-volume claim.
# Geometry is copied from Section 6.2.2; the stereographic projection,
# Green boundary integral, and circle-arc formulas are from Sections 2.2-2.3.
set -euo pipefail
ID=busa2005-arvo-adul
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCR="/mnt/mishe-scratch/reproducibility-tail/$ID"
mkdir -p "$E" "$SCR/impl" "$SCR/pass1" "$SCR/pass2"
cp "$here/impl/arvo_union.py" "$SCR/impl/arvo_union.py"
cp "$here/evidence/input.dat" "$SCR/input.dat"
cd "$root"
echo "paper=Buša et al. (2005), Sections 2.2-2.3 and 6.2.2"
echo "basis=reimplemented; original archive fetch is recorded in evidence/original-attempt.txt"
echo "python=$(python3 --version 2>&1)"
echo "sandbox=tools/sandbox.sh; CPU=200%; memory=3G; wall=3600s; no network"
tools/sandbox.sh "$ID" -- bash -c 'set -e; python3 --version; python3 /work/impl/arvo_union.py /work/input.dat' > "$E/replay-pass1.log" 2>&1
cp "$E/replay-pass1.log" "$SCR/pass1/output.log"
tools/sandbox.sh "$ID" -- bash -c 'set -e; python3 --version; python3 /work/impl/arvo_union.py /work/input.dat' > "$E/replay-pass2.log" 2>&1
cp "$E/replay-pass2.log" "$SCR/pass2/output.log"
V1="$(awk '/^VALUE / {print $3}' "$E/replay-pass1.log")"
V2="$(awk '/^VALUE / {print $3}' "$E/replay-pass2.log")"
test -n "$V1" && test "$V1" = "$V2"
cat "$E/replay-pass1.log"
printf 'VALUE three_sphere_union_volume %s\n' "$V1"
