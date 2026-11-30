#!/usr/bin/env bash
# Rebuilds and reruns the TOMS 917 (Lawrence, Corless and Jeffrey 2012) claim.
#
# The only network step fetches https://netlib.org/toms/917.zip into the sandbox
# and checks the sha256 pinned below (the scout did not compute one). The zip is
# unpacked with Python's zipfile (never executed as a shell script) and its six
# pinned members are hash-checked. G1 uses the authors' own C/Drivers/Makefile
# (`make` compiles test_boundary.c and ../Src/wright.c, then runs it) unchanged;
# the first row of the generated Results.dat is compared with the first row of
# the shipped C/Drivers/results.dat. Pass 2 unpacks the same bytes afresh and
# compiles the same two source files with different flags (-O0,
# -ffp-contract=off) into a separate binary.
#
# The registered claim compares the Re and Im columns componentwise with the
# shipped reference at absolute tolerance 1e-5. Both columns are printed below,
# one VALUE line per claimed value.
set -uo pipefail
ID=lawrence2012-wrightomega-917
URL=https://netlib.org/toms/917.zip
SHA=8b5a2600d54a8376f24485680bb352f8afa0dcdfbdfdd5c8ace4d07e28eb39eb
REF_SHA=f384b2203cc20cc0f01ec7804d971564d39f72fad5f6fd48f7848b5cf1d61b82
SRC_SHA=3edc5cdf3310b6759991a6ff6a7e512bb475610858f9c17dac1fcb130d8b028e
HDR_SHA=bde34b6ac036236e9f5c5014c9d37e5b9881ad628703befc4b424c254f7bf163
DRIVER_SHA=acf54c0861ab19618f7ca42cb401a524376841da42bce7ce543b0f6ad181e294
DMK_SHA=a38a81adbe6fcf4b568662783f149b29bb45f7edc6e74dd9b9cf0f5cba15eede
SMK_SHA=6f66b764b2990853524a262828f92be7ceb7ef1190b7d3ad54f10d897bfa315c
NAME_RE='Re omega(z) first boundary row (shipped C/Drivers/results.dat)'
NAME_IM='Im omega(z) first boundary row (shipped C/Drivers/results.dat)'
PAPER_RE=-3.689001
PAPER_IM=3.962752
TOL=1e-5
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.txt}"
mkdir -p "$E/reference" "$SCRATCH"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: 917.zip (sha256 checked) and its pinned members"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; cd /work; \
  curl -fsSL --max-time 120 -o /work/917.zip '$URL'; \
  echo '$SHA  /work/917.zip' | sha256sum -c -; \
  python3 -c 'import zipfile; z=zipfile.ZipFile(\"/work/917.zip\"); ns=z.namelist(); \
    assert all(not n.startswith(\"/\") and \"..\" not in n.split(\"/\") for n in ns); \
    z.extractall(\"/work/unpack\")'; \
  wc -c /work/917.zip > /work/fetched-sizes.txt; \
  cc --version | head -1 > /work/compiler.txt; \
  sha256sum /work/unpack/917/C/Src/wright.c /work/unpack/917/C/Src/wright.h \
    /work/unpack/917/C/Src/Makefile /work/unpack/917/C/Drivers/test_boundary.c \
    /work/unpack/917/C/Drivers/Makefile /work/unpack/917/C/Drivers/results.dat \
    > /work/member-hashes.txt; \
  cat /work/fetched-sizes.txt /work/compiler.txt /work/member-hashes.txt" || { echo FETCH-FAILED; exit 1; }
cp "$SCRATCH/fetched-sizes.txt" "$E/fetched-sizes.txt"
cp "$SCRATCH/compiler.txt" "$E/compiler.txt"
cp "$SCRATCH/member-hashes.txt" "$E/member-hashes.txt"
cp "$SCRATCH/unpack/917/C/Drivers/results.dat" "$E/reference/results.dat"
cp "$SCRATCH/unpack/917/C/Drivers/test_boundary.c" "$E/test_boundary.c"
cp "$SCRATCH/unpack/917/C/Drivers/Makefile" "$E/Drivers-Makefile"
cp "$SCRATCH/unpack/917/C/Src/wright.c" "$E/wright.c"
cp "$SCRATCH/unpack/917/C/Src/wright.h" "$E/wright.h"
cp "$SCRATCH/unpack/917/C/Src/Makefile" "$E/Src-Makefile"
echo "$REF_SHA  $E/reference/results.dat" | sha256sum -c - || exit 1
echo "$SRC_SHA  $E/wright.c" | sha256sum -c - || exit 1
echo "$HDR_SHA  $E/wright.h" | sha256sum -c - || exit 1
echo "$DRIVER_SHA  $E/test_boundary.c" | sha256sum -c - || exit 1
echo "$DMK_SHA  $E/Drivers-Makefile" | sha256sum -c - || exit 1
echo "$SMK_SHA  $E/Src-Makefile" | sha256sum -c - || exit 1

echo "== G1 original attempt: the authors' Makefile and unchanged driver"
tools/sandbox.sh "$ID" -- sh -c 'cd /work/unpack/917/C/Drivers; \
  make > /work/make-pass1-stdout.txt 2>/work/make-pass1-stderr.txt; echo build_exit=$?; \
  timeout 300 ./test_boundary > /work/run-pass1-stdout.txt 2>/work/run-pass1-stderr.txt; \
  echo run_exit=$?; cp Results.dat /work/pass1-results.dat; wc -l Results.dat' \
  > "$E/original-attempt.txt" 2>&1
cat "$E/original-attempt.txt"
grep -qx 'build_exit=0' "$E/original-attempt.txt" && grep -qx 'run_exit=0' "$E/original-attempt.txt" \
  || { echo G1-FAILED; exit 1; }
cp "$SCRATCH/pass1-results.dat" "$E/pass1-results.dat" || exit 1

echo "== pass 2: fresh unpack of the same bytes, -O0 -ffp-contract=off"
tools/sandbox.sh "$ID" -- sh -c 'python3 -c "import zipfile; z=zipfile.ZipFile(\"/work/917.zip\"); z.extractall(\"/work/pass2\")"; \
  cd /work/pass2/917/C/Drivers; \
  cc -std=gnu99 -O0 -ffp-contract=off -I../Src -o /work/test-boundary-pass2 \
    test_boundary.c ../Src/wright.c -lm > /work/build2-stdout.txt 2>/work/build2-stderr.txt; \
  echo build_exit=$?; \
  timeout 300 /work/test-boundary-pass2 > /work/run-pass2-stdout.txt 2>/work/run-pass2-stderr.txt; \
  echo run_exit=$?; cp Results.dat /work/pass2-results.dat; wc -l /work/pass2-results.dat' \
  > "$E/pass2-run.log" 2>&1
cat "$E/pass2-run.log"
grep -qx 'build_exit=0' "$E/pass2-run.log" && grep -qx 'run_exit=0' "$E/pass2-run.log" \
  || { echo PASS2-FAILED; exit 1; }
cp "$SCRATCH/pass2-results.dat" "$E/pass2-results.dat" || exit 1

echo "== compare both passes with the authors' shipped results.dat"
diff -u "$E/reference/results.dat" "$E/pass1-results.dat" > "$E/diff-pass1-vs-reference.txt"; echo "pass1_diff_exit=$?"
diff -u "$E/reference/results.dat" "$E/pass2-results.dat" > "$E/diff-pass2-vs-reference.txt"; echo "pass2_diff_exit=$?"
diff -u "$E/pass1-results.dat" "$E/pass2-results.dat" > "$E/diff-pass1-vs-pass2.txt"; echo "passes_diff_exit=$?"

echo "== values: first boundary row, Re and Im, as registered"
python3 -I - "$E/reference/results.dat" "$E/pass1-results.dat" "$E/pass2-results.dat" \
  "$NAME_RE" "$NAME_IM" "$PAPER_RE" "$PAPER_IM" "$TOL" <<'PY' | tee "$E/values.txt"
import sys

paths = sys.argv[1:4]
name_re, name_im = sys.argv[4:6]
paper_re, paper_im, tol = float(sys.argv[6]), float(sys.argv[7]), float(sys.argv[8])
rows = []
for path in paths:
    lines = [line.split() for line in open(path, encoding="utf-8") if line.strip()]
    if len(lines) != 3200 or any(len(line) != 4 for line in lines):
        sys.exit(f"expected 3200 four-column rows in {path}, got {len(lines)}")
    rows.append((float(lines[0][2]), float(lines[0][3])))
if abs(rows[0][0] - paper_re) > 1e-12 or abs(rows[0][1] - paper_im) > 1e-12:
    sys.exit(f"shipped first row {rows[0]} does not match the registered claim")
for ours in rows[1:]:
    if abs(ours[0] - rows[0][0]) > tol or abs(ours[1] - rows[0][1]) > tol:
        sys.exit(f"computed first row {ours} is outside the registered tolerance of {rows[0]}")
print(f"VALUE {name_re} {rows[1][0]:.6f}")
print(f"VALUE {name_im} {rows[1][1]:.6f}")
PY
grep -q '^VALUE ' "$E/values.txt" || { echo VALUE-FAILED; exit 1; }
echo "== done; scratch at $SCRATCH"
