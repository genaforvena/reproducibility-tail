#!/usr/bin/env bash
# Rebuilds and reruns the registered claim for robinson2002-r2d2lri-816
# (ACM TOMS Algorithm 816, Robinson & Hill 2002; netlib.org/toms/816.gz).
# Everything that fetches or runs the authors' code goes through tools/sandbox.sh.
#
# Fetch: the only network step; the archive sha256 is checked here on every run.
# Unpack: gunzip and run the shell archive with /bin/sh in an empty tree.
# G1: the documented single-directory g++ build of the unmodified authors' files fails
#     because the 2001 code uses <iostream.h>, <fstream.h> and <iomanip.h>.
# Patch step (build-only): compatibility headers and forward declarations for the
#     friend functions are placed OUTSIDE the authors' tree in /work/compat; no
#     source byte is edited. The authors' sources are compiled unmodified.
# Manifests pre/mid/post bracket the build; the build command is recorded with
#     tools/verify_sources.py record.
# Run: the unmodified sample driver writes r2d2lri_sample.out; the registered value
#     is the I30 block for 'Requested accuracy = 6 significant figures'.
set -uo pipefail
ID=robinson2002-r2d2lri-816
URL=https://netlib.org/toms/816.gz
EXPECT=3f1ed69f1d9bf292f60a9f858a523f00e43be8dca368697f138ad7c2c9d6a83a
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E" "$SCR"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch and verify: 816.gz from netlib, sha256 checked, unpack with /bin/sh"
tools/sandbox.sh --fetch "$ID" -- bash -c "cd /work; \
  test -s /work/816.gz || curl -fsSL -o /work/816.gz '$URL'; \
  echo '$EXPECT  /work/816.gz' | sha256sum -c - > /work/archive-sha256-check.txt; \
  cat /work/archive-sha256-check.txt; \
  rm -rf /work/tree; mkdir -p /work/tree; cd /work/tree; gunzip -c /work/816.gz | /bin/sh"
cp "$SCR/archive-sha256-check.txt" "$E/archive-sha256-check.txt"
grep -q ': OK' "$SCR/archive-sha256-check.txt" || { echo "archive sha256 mismatch"; exit 1; }
find "$SCR/tree" -type f | sort

echo "== manifest pre (right after unpack, before any patch)"
rm -rf "$E/manifests"; mkdir -p "$E/manifests"
python3 -I tools/verify_sources.py manifest "$SCR/tree" > "$E/manifests/manifest.pre" || exit 1

echo "== G1 original attempt: documented single-directory g++ build, authors' files as shipped"
tools/sandbox.sh "$ID" -- bash -c 'set -o pipefail; rm -rf /work/orig; mkdir -p /work/orig; \
  cp /work/tree/C++/Dp/Src/r2d2lri.h /work/tree/C++/Dp/Src/r2d2lri.cpp /work/tree/C++/Dp/Drivers/r2d2lri_sample.cpp /work/orig/; \
  cd /work/orig; g++ -O2 r2d2lri.cpp r2d2lri_sample.cpp -o sample 2>&1; echo "g++ exit=${PIPESTATUS[0]}"' \
  > "$E/original-attempt-build.log" 2>&1
cat "$E/original-attempt-build.log"

echo "== patch step: compatibility headers outside the tree (no edited source byte)"
tools/sandbox.sh "$ID" -- bash -c 'set -e; rm -rf /work/compat; mkdir -p /work/compat; \
  printf "#include <iostream>\n" > /work/compat/iostream.h; \
  printf "#include <fstream>\n" > /work/compat/fstream.h; \
  printf "#include <iomanip>\n" > /work/compat/iomanip.h; \
  cat > /work/compat/prelude.h <<"EOF"
#include <iostream>
#include <fstream>
#include <iomanip>
using std::cerr;
using std::endl;
using std::ofstream;
using std::ios;
using std::setiosflags;
using std::setprecision;
int infinite(double);
double max(double, double);
double max(double, double, double);
double max(int, int);
unsigned min(unsigned, unsigned);
EOF
  ls -l /work/compat'

echo "== manifest mid (immediately before the build)"
python3 -I tools/verify_sources.py manifest "$SCR/tree" > "$E/manifests/manifest.mid" || exit 1

echo "== build: unmodified authors' sources, compatibility headers included from /work/compat"
BUILD_CMD='mkdir -p /work/build && cd /work/tree && g++ -O2 -include /work/compat/prelude.h -I/work/compat -IC++/Dp/Src C++/Dp/Src/r2d2lri.cpp C++/Dp/Drivers/r2d2lri_sample.cpp -o /work/build/sample; echo "g++ exit=$?"'
tools/sandbox.sh "$ID" -- bash -c "$BUILD_CMD" > "$E/build-run.log" 2>&1
cat "$E/build-run.log"

echo "== run: the authors' sample driver, no edited integrand or requested accuracy"
tools/sandbox.sh "$ID" -- bash -c 'cd /work/build && ./sample > r2d2lri_sample.out 2> run.err; echo "run exit=$?"' > "$E/run-console.log" 2>&1
cat "$E/run-console.log"
cp "$SCR/build/r2d2lri_sample.out" "$E/run-pass1.out"
cp "$SCR/build/run.err" "$E/run-pass1.err" 2>/dev/null || true

echo "== manifest post (after build and run)"
python3 -I tools/verify_sources.py manifest "$SCR/tree" > "$E/manifests/manifest.post" || exit 1

echo "== build-only record (exit 0 means only the build environment differs)"
python3 -I tools/verify_sources.py record --repo . --id "$ID" \
  --pre "$E/manifests/manifest.pre" --mid "$E/manifests/manifest.mid" --post "$E/manifests/manifest.post" \
  --command "$BUILD_CMD" || echo "record exit=$? (2 means a source changed before the build)"

echo "== shipped reference and produced output"
cp "$SCR/tree/C++/Dp/Drivers/res" "$E/shipped-res.txt"
sha256sum "$E/shipped-res.txt" | tee "$E/shipped-res.sha256"
diff -u "$E/shipped-res.txt" "$E/run-pass1.out" > "$E/compare-res.txt"; echo "diff exit=$? (only the two I1 actual-error digits are expected to differ)"

val() { awk '/Requested accuracy = 6 significant figures/ {f=1; next} f && /The computed value of I30 is/ {print $NF; exit}' "$1"; }
OURS="$(val "$E/run-pass1.out")"
awk -v ours="$OURS" 'BEGIN {printf "shipped 3.14159259152384e+00, ours %s, difference %.3g (tol 1e-08)\n", ours, ours - 3.14159259152384e+00}'
echo "VALUE i30_6fig $OURS"
