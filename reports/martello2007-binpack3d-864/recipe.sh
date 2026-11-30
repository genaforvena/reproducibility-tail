#!/usr/bin/env bash
# Rebuilds and reruns the TOMS 864 (Martello et al. 2007, binpack3d) claim.
#
# The only network step fetches www.netlib.org/toms/864.zip into the sandbox and
# checks the sha256 registered by the scout. The zip is unpacked with Python's
# zipfile (never executed), and its four pinned members are hash-checked.
# G1 compiles the authors' unchanged C/Dp/Src/src.c and
# C/Dp/Drivers/driver.c with their documented `gcc -ansi -O5 ... -lm` and runs
# it with the authors' C/Dp/Drivers/data1 on stdin. Pass 2 unpacks the same
# archive bytes afresh, compiles with -O0 and runs separately. The registered
# value is TEST 1 z in the shipped res1; z is computed by binpack3d, not read
# from the input. The machine-dependent `time` column is not part of the claim.
set -uo pipefail
ID=martello2007-binpack3d-864
URL=https://www.netlib.org/toms/864.zip
SHA=749fa0e1dccf0d64b5aa39630c9dd188eaaaa282c5d6e3020241c1407e83110e
REF_SHA=84982b26f3c44b209ba266187f203945a54bccc5f8411a825b8d34f31fa1f379
SRC_SHA=c9b44eb23fa7d036e7d46eb843109ea74d5918bd3da35978654c83104246196e
DRIVER_SHA=57a0f6fd670e2b3fb2f87150d828552e779eed0f634954d6a34f676c3a8b22cf
DATA_SHA=21c80565c29bbb8c23804d41206af01ada7ce6c6245d34d2645d10bc1138b110
EXPECT=18
NAME='TEST 1 z (shipped C/Dp/Drivers/res1)'
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E/reference" "$SCRATCH"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: 864.zip (sha256 checked) and its pinned members"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; cd /work; \
  curl -fsSL --max-time 120 -o /work/864.zip '$URL'; \
  echo '$SHA  /work/864.zip' | sha256sum -c -; \
  python3 -c 'import zipfile; z=zipfile.ZipFile(\"/work/864.zip\"); ns=z.namelist(); \
    assert all(not n.startswith(\"/\") and \"..\" not in n.split(\"/\") for n in ns); \
    z.extractall(\"/work/pre\")'; \
  wc -c /work/864.zip > /work/fetched-sizes.txt; \
  gcc --version | head -1 > /work/gcc-version.txt; \
  sha256sum /work/pre/864/C/Dp/Src/src.c /work/pre/864/C/Dp/Drivers/driver.c \
    /work/pre/864/C/Dp/Drivers/data1 /work/pre/864/C/Dp/Drivers/res1 > /work/member-hashes.txt; \
  cat /work/fetched-sizes.txt /work/gcc-version.txt /work/member-hashes.txt" || { echo FETCH-FAILED; exit 1; }
cp "$SCRATCH/fetched-sizes.txt" "$E/fetched-sizes.txt"
cp "$SCRATCH/gcc-version.txt" "$E/gcc-version.txt"
cp "$SCRATCH/member-hashes.txt" "$E/member-hashes.txt"
cp "$SCRATCH/pre/864/C/Dp/Drivers/res1" "$E/reference/res1.txt"
cp "$SCRATCH/pre/864/C/Dp/Drivers/data1" "$E/data1.txt"
cp "$SCRATCH/pre/864/C/Dp/Src/src.c" "$E/src.c"
cp "$SCRATCH/pre/864/C/Dp/Drivers/driver.c" "$E/driver.c"
cat "$E/fetched-sizes.txt" "$E/gcc-version.txt" "$E/member-hashes.txt"
echo "$REF_SHA  $E/reference/res1.txt" | sha256sum -c - || exit 1
echo "$SRC_SHA  $E/src.c" | sha256sum -c - || exit 1
echo "$DRIVER_SHA  $E/driver.c" | sha256sum -c - || exit 1
echo "$DATA_SHA  $E/data1.txt" | sha256sum -c - || exit 1

echo "== G1 original attempt: authors' documented build and unchanged input"
tools/sandbox.sh "$ID" -- sh -c 'mkdir -p /work/run1; cd /work/run1; \
  gcc -ansi -o /work/bin3dbpp-pass1 -O5 /work/pre/864/C/Dp/Src/src.c \
    /work/pre/864/C/Dp/Drivers/driver.c -lm > /work/build1-stdout.txt 2>/work/build1-stderr.txt; \
  echo build_exit=$?; \
  timeout 600 /work/bin3dbpp-pass1 < /work/pre/864/C/Dp/Drivers/data1 \
    > /work/out-pass1.txt 2>/work/err-pass1.txt; echo run_exit=$?' > "$E/original-attempt.log" 2>&1
grep -E '^(build|run)_exit=' "$E/original-attempt.log"
grep -qx 'build_exit=0' "$E/original-attempt.log" && grep -qx 'run_exit=0' "$E/original-attempt.log" || { echo G1-FAILED; exit 1; }
cp "$SCRATCH/build1-stderr.txt" "$E/build1-stderr.txt" || true
cp "$SCRATCH/err-pass1.txt" "$E/pass1-stderr.txt" || true
cp "$SCRATCH/out-pass1.txt" "$E/pass1-stdout.txt" || exit 1

echo "== pass 2: fresh unpack of the same bytes, gcc -ansi -O0, separate directory"
tools/sandbox.sh "$ID" -- sh -c 'set -e; rm -rf /work/pass2; \
  python3 -c "import zipfile; z=zipfile.ZipFile(\"/work/864.zip\"); z.extractall(\"/work/pass2\")"; \
  echo unpack_exit=$?; mkdir -p /work/run2; cd /work/run2; \
  gcc -ansi -O0 -o /work/bin3dbpp-pass2 /work/pass2/864/C/Dp/Src/src.c \
    /work/pass2/864/C/Dp/Drivers/driver.c -lm > /work/build2-stdout.txt 2>/work/build2-stderr.txt; \
  echo build_exit=$?; \
  timeout 600 /work/bin3dbpp-pass2 < /work/pass2/864/C/Dp/Drivers/data1 \
    > /work/out-pass2.txt 2>/work/err-pass2.txt; echo run_exit=$?' > "$E/pass2-run.log" 2>&1
grep -E '^(unpack|build|run)_exit=' "$E/pass2-run.log"
grep -qx 'unpack_exit=0' "$E/pass2-run.log" && grep -qx 'build_exit=0' "$E/pass2-run.log" \
  && grep -qx 'run_exit=0' "$E/pass2-run.log" || { echo PASS2-FAILED; exit 1; }
cp "$SCRATCH/build2-stderr.txt" "$E/build2-stderr.txt" || true
cp "$SCRATCH/err-pass2.txt" "$E/pass2-stderr.txt" || true
cp "$SCRATCH/out-pass2.txt" "$E/pass2-stdout.txt" || exit 1

echo "== compare both passes with the authors' shipped res1 (byte-level evidence)"
diff "$E/reference/res1.txt" "$E/pass1-stdout.txt" > "$E/diff-pass1-vs-reference.txt"; echo "pass1_diff_exit=$?"
diff "$E/reference/res1.txt" "$E/pass2-stdout.txt" > "$E/diff-pass2-vs-reference.txt"; echo "pass2_diff_exit=$?"
diff "$E/pass1-stdout.txt" "$E/pass2-stdout.txt" > "$E/diff-pass1-vs-pass2.txt"; echo "passes_diff_exit=$?"

echo "== value: TEST 1 z, parsed from reference and both runs"
python3 -I - "$E/reference/res1.txt" "$E/pass1-stdout.txt" "$E/pass2-stdout.txt" "$NAME" "$EXPECT" <<'PY' | tee "$E/values.txt"
import re
import sys

paths, name, expect = sys.argv[1:4], sys.argv[4], int(sys.argv[5])
row = re.compile(r"^\s*1\s*:\s*lb\s+\d+\s+z\s+(\d+)\s+node\b", re.M)
values = []
for path in paths:
    found = row.findall(open(path, encoding="utf-8").read())
    if len(found) != 1:
        sys.exit(f"expected one TEST 1 z row in {path}, got {len(found)}")
    values.append(int(found[0]))
if any(v != expect for v in values) or len(set(values)) != 1:
    sys.exit(f"TEST 1 z disagrees: reference/pass1/pass2 = {values}, expected {expect}")
print(f"VALUE {name} {values[0]}")
PY
grep -q '^VALUE ' "$E/values.txt" || { echo VALUE-FAILED; exit 1; }
echo "== done; scratch at $SCRATCH"
