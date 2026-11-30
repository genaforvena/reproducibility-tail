#!/usr/bin/env bash
# Rebuilds and reruns the registered claim for drezner1993-dmv-725
# (ACM TOMS 725, Drezner 1993; netlib.org/toms/725.gz).
# All fetching and all execution of the authors' code go through tools/sandbox.sh.
#
# G1: the archive ships ONE self-contained Fortran source (725.f) with a
# no-input test driver. It is compiled unmodified with gfortran 16.2.0 -O2
# and run. Its first printed CALCULATED probability, 0.72437, equals the
# driver's shipped RESULT(1)=0.72437 (registered tolerance 1e-5 absolute).
# The full DIFF column is 1e-6 scale, far below that tolerance.
set -uo pipefail
ID=drezner1993-dmv-725
URL=https://www.netlib.org/toms/725.gz
EXPECT=c51be5c304d6a5894fb34dd7ce360816eff7e0250112bdae900d67f9b3d563b3
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: 725.gz (sha256 checked), unpack, gfortran 16 in /work/env if missing"
tools/sandbox.sh --fetch "$ID" -- bash -c "set -e; test -s /work/725.gz || curl -fsSL -o /work/725.gz '$URL'; echo '$EXPECT  /work/725.gz' | sha256sum -c - > /work/archive-sha256-check.txt; cat /work/archive-sha256-check.txt; gunzip -c /work/725.gz > /work/725.f; test -x /work/env/bin/gfortran || { curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; mkdir -p /work/mm && tar -xjf /work/mm.tar.bz2 -C /work/mm bin/micromamba; /work/mm/bin/micromamba create -y -q -r /work/mm/root -p /work/env -c conda-forge --override-channels gfortran; }; /work/env/bin/gfortran --version | sed -n 1p" || exit 1
cp "$SCR/archive-sha256-check.txt" "$E/archive-sha256-check.txt"
grep -q ': OK' "$SCR/archive-sha256-check.txt" || { echo "archive sha256 mismatch"; exit 1; }
cp "$SCR/725.f" "$E/shipped-725.f"
sha256sum "$E/shipped-725.f" > "$E/shipped-source-sha256.txt"

echo "== G1 original attempt: authors' unmodified self-contained source"
tools/sandbox.sh "$ID" -- bash -c 'set -e; export PATH=/work/env/bin:$PATH; mkdir -p /work/build /work/run1; gfortran -O2 -o /work/build/main /work/725.f > /work/build.log 2>&1; echo build_exit=0; /work/build/main > /work/run1/stdout.txt 2> /work/run1/stderr.txt; echo run_exit=$?; cat /work/run1/stdout.txt' > "$E/recipe-run-output.log" 2>&1 || exit 1
cat "$E/recipe-run-output.log"
cp "$SCR/build.log" "$E/recipe-build.log"
cp "$SCR/run1/stdout.txt" "$E/run-pass1-stdout.txt"
cp "$SCR/run1/stderr.txt" "$E/run-pass1-stderr.txt"
sha256sum "$E/run-pass1-stdout.txt" > "$E/stdout-sha256.txt"

echo "== compare with the shipped reference (DATA RESULT(1) = .72437)"
OURS="$(awk 'NR==2 {print $2; exit}' "$E/run-pass1-stdout.txt")"
[ -n "$OURS" ] || { echo "failed to extract the first calculated probability"; exit 1; }
python3 -c 'import sys; print("first case CALCULATED %s, shipped TRUE 0.72437, registered tol 1e-5 absolute" % sys.argv[1])' "$OURS"
printf 'VALUE dmv_bivariate_prob_case1 %s\n' "$OURS"
