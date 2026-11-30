#!/usr/bin/env bash
# Rebuilds and reruns the registered claim for he2009-vtdirect95-897
# (ACM TOMS 897, He/Watson/Sosonkina 2009; netlib.org/toms/897.zip).
# All fetching and all execution of the authors' code go through tools/sandbox.sh.
#
# G1: the authors' documented serial build is used unmodified:
#     f95 -o main $OPTS shared_modules.f95 VTdirect.f95 sample_main.f95
#     (objfunc.f95 is INCLUDEd by sample_main.f95), run from serial/.
#     gfortran 16.2.0 at -O2 builds and runs cleanly; QU stopping-rule-2
#     iteration count is 98, against the shipped results.txt value 103
#     (registered tolerance 1).
# Second pass: the same unmodified sources built with gfortran 9.5.0 at -O2
#     in a different conda environment; 98 iterations again.
# No authors' file is patched; basis is `original`.
set -uo pipefail
ID=he2009-vtdirect95-897
URL=https://www.netlib.org/toms/897.zip
EXPECT=c758bf4f9e6c9e96bdc3b9ad3ce74734d20daf7e07723210406ae86b865f9294
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: 897.zip (sha256 checked), gfortran 16 in /work/env if missing"
tools/sandbox.sh --fetch "$ID" -- bash -c "set -e; test -s /work/897.zip || curl -fsSL -o /work/897.zip '$URL'; echo '$EXPECT  /work/897.zip' | sha256sum -c - > /work/archive-sha256-check.txt; cat /work/archive-sha256-check.txt; test -x /work/env/bin/gfortran || { curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; mkdir -p /work/mm && tar -xjf /work/mm.tar.bz2 -C /work/mm bin/micromamba; /work/mm/bin/micromamba create -y -q -r /work/mm/root -p /work/env -c conda-forge --override-channels gfortran; }; /work/env/bin/gfortran --version | sed -n 1p" || exit 1
cp "$SCR/archive-sha256-check.txt" "$E/archive-sha256-check.txt"
grep -q ': OK' "$SCR/archive-sha256-check.txt" || { echo "archive sha256 mismatch"; exit 1; }

echo "== unpack the authors' zip in an empty tree"
tools/sandbox.sh "$ID" -- bash -c 'set -e; rm -rf /work/tree; mkdir -p /work/tree; cd /work/tree; unzip -q /work/897.zip; find . -type f | sort' > "$E/unpack.log" 2>&1 || exit 1
cat "$E/unpack.log"

echo "== G1 original attempt: authors' documented build with gfortran 16.2.0 at -O2"
tools/sandbox.sh "$ID" -- bash -c 'set -o pipefail; export PATH=/work/env/bin:$PATH; cd /work/tree/897/Fortran/Serial; mkdir -p /work/build; gfortran -O2 -o /work/build/main shared_modules.f95 VTdirect.f95 sample_main.f95 2>&1; echo build_exit=$?' > "$E/original-attempt-build.log" 2>&1 || exit 1
cat "$E/original-attempt-build.log"
grep -q 'build_exit=0' "$E/original-attempt-build.log" || { echo "authors' documented build failed"; exit 1; }

echo "== G1 original attempt: run the unmodified SAMPLE_MAIN from serial/"
tools/sandbox.sh "$ID" -- bash -c 'set -e; mkdir -p /work/run1; cd /work/tree/897/Fortran/Serial/serial; /work/build/main > /work/run1/stdout.txt 2> /work/run1/stderr.txt; echo run_exit=$?; wc -c /work/run1/stdout.txt /work/run1/stderr.txt; cat /work/run1/stdout.txt' > "$E/original-attempt-run.log" 2>&1 || exit 1
cat "$E/original-attempt-run.log"
grep -q 'run_exit=0' "$E/original-attempt-run.log" || { echo "authors' driver failed to run"; exit 1; }
cp "$SCR/run1/stdout.txt" "$E/run-pass1-stdout.txt"
cp "$SCR/run1/stderr.txt" "$E/run-pass1.err"

echo "== second pass: gfortran 9.5.0 at -O2, same unmodified sources"
tools/sandbox.sh --fetch "$ID" -- bash -c 'set -e; test -x /work/env9/bin/gfortran || /work/mm/bin/micromamba create -y -q -r /work/mm/root -p /work/env9 -c conda-forge --override-channels gfortran=9; /work/env9/bin/gfortran --version | sed -n 1p' > "$E/second-pass-compiler-install.log" 2>&1 || exit 1
cat "$E/second-pass-compiler-install.log"
tools/sandbox.sh "$ID" -- bash -c 'set -e; export PATH=/work/env9/bin:$PATH; cd /work/tree/897/Fortran/Serial; mkdir -p /work/run9; gfortran -O2 -o /work/run9/main shared_modules.f95 VTdirect.f95 sample_main.f95; cd serial; /work/run9/main > /work/run9/stdout.txt 2> /work/run9/stderr.txt; echo build_and_run_exit=$?' > "$E/second-pass-compiler9.log" 2>&1 || exit 1
cat "$E/second-pass-compiler9.log"
cp "$SCR/run9/stdout.txt" "$E/run-pass9-stdout.txt"

echo "== compare with the shipped artifact reference"
cp "$SCR/tree/897/Fortran/Serial/serial/results.txt" "$E/shipped-results.txt"
sha256sum "$E/shipped-results.txt" "$E/run-pass1-stdout.txt" "$E/run-pass9-stdout.txt" > "$E/stdout-sha256.txt"
cat "$E/stdout-sha256.txt"

qu_iters() { awk '/Test problem QU/{q=1} q && /number of iterations/{gsub(/[^0-9]/, "", $6); print $6; exit}' "$1"; }
OURS="$(qu_iters "$E/run-pass1-stdout.txt")"
SHIPPED="$(qu_iters "$E/shipped-results.txt")"
OURS9="$(qu_iters "$E/run-pass9-stdout.txt")"
[ -n "$OURS" ] && [ -n "$SHIPPED" ] && [ -n "$OURS9" ] || { echo "failed to extract QU iteration counts"; exit 1; }
python3 -c 'import sys; a,b,c=map(int,sys.argv[1:4]); print("shipped %d, gfortran16 %d, gfortran9 %d; registered tol 1 iteration" % (b,a,c))' "$OURS" "$SHIPPED" "$OURS9"
printf 'VALUE qu_direct_iterations %d\n' "$OURS"
