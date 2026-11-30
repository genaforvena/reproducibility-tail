#!/usr/bin/env bash
# Rebuilds and reruns the TOMS 770 (Costantini 1997) shipped-reference claim.
#
# Fetch (the only network step, inside the sandbox): www.netlib.org/toms/770.gz,
# sha256 checked against the queue entry, gunzipped to /work/pre/770.shar. The
# shell archive is NEVER executed: impl/shar_unpack.py parses its heredocs and
# copies their bytes verbatim. gfortran is installed into /work/env with
# micromamba when the scratch directory is empty (as in a clean replay).
#
# G1 original attempt: the authors' Drivers/Dp/driver.f built with their
# Src/Dp/src.f, run in a directory holding data1 and data2. The driver writes
# its results to RES; the produced RES is compared to the shipped RES.
#
# G3: pass 1 is -O2; pass 2 unpacks the same archive bytes afresh and builds
# with -O0 in a separate directory. Both print the claimed EXAMPLE 1 D(0).
set -uo pipefail
ID=costantini1997-bvspis-770
URL=https://www.netlib.org/toms/770.gz
SHA=a0dd6e64ff4b9577d695cf1afe84190b00ee20c2013026e645b3fe5141f7f75c
SHAR_SHA=bcba5a2d68b989f3929561aa109d33a18ce132c1649a90cd94907dd88d01cb62
REF_SHA=d708ce225e1f7de6024d2ee17faacb56e37df6eef42c5f3063c06a612cd71ccb
DRIVER_SHA=dcbcb986dbc46b95891d651875ee2ff263f0b09f60232aa82145a3777586b3ea
SRC_SHA=d7f9153169aa6bec3f45f0522a28ccde243e2e95ff796f285b6c4a8c2cc1db69
NAME='EXAMPLE 1 D(0) (shipped RES)'
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E/reference" "$SCRATCH"
cp "$here/impl/shar_unpack.py" "$SCRATCH/shar_unpack.py"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: 770.gz (sha256 checked), gunzip to 770.shar; gfortran in /work/env if missing"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; mkdir -p /work/pre; cd /work/pre; \
  curl -fsSL -o /work/770.gz '$URL'; echo '$SHA  /work/770.gz' | sha256sum -c -; \
  gzip -dc /work/770.gz > /work/pre/770.shar; \
  echo '$SHAR_SHA  /work/pre/770.shar' | sha256sum -c -; \
  if ! test -x /work/env/bin/gfortran; then \
    curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; \
    mkdir -p /work/bin; tar -xjf /work/mm.tar.bz2 -C /work bin/micromamba; \
    /work/bin/micromamba create -y -q -p /work/env -r /work/mamba -c conda-forge gfortran; \
  fi; \
  /work/env/bin/gfortran --version | head -1 > /work/gfortran-version.txt; \
  echo '$SHAR_SHA  /work/pre/770.shar' > /work/checked-sha.txt" || { echo FETCH-FAILED; exit 1; }
cp "$SCRATCH/gfortran-version.txt" "$E/gfortran-version.txt"
cp "$SCRATCH/checked-sha.txt" "$E/checked-sha.txt"
cat "$E/gfortran-version.txt" "$E/checked-sha.txt"

echo "== unpack with a text parser (never execute the shell archive)"
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/pre/unpacked /work/run1 /work/pass2 /work/run2'
tools/sandbox.sh "$ID" -- python3 /work/shar_unpack.py /work/pre/770.shar /work/pre/unpacked > "$E/unpack.log" 2>&1 || { echo UNPACK-FAILED; exit 1; }
cat "$E/unpack.log"
cp "$SCRATCH/pre/unpacked/Drivers/Dp/RES" "$E/reference/RES.txt"
echo "$REF_SHA  $E/reference/RES.txt" | sha256sum -c - || exit 1
echo "$DRIVER_SHA  $SCRATCH/pre/unpacked/Drivers/Dp/driver.f" | sha256sum -c - || exit 1
echo "$SRC_SHA  $SCRATCH/pre/unpacked/Src/Dp/src.f" | sha256sum -c - || exit 1

echo "== G1 original attempt: the authors' documented build and driver"
tools/sandbox.sh "$ID" -- sh -c 'set -e; mkdir -p /work/run1; cd /work/pre/unpacked/Drivers/Dp; \
  cp data1 data2 /work/run1/; export PATH=/work/env/bin:$PATH; cd /work/run1; \
  gfortran -O2 -o /work/driver-as-is /work/pre/unpacked/Drivers/Dp/driver.f \
    /work/pre/unpacked/Src/Dp/src.f > /work/build1-stdout.txt 2>/work/build1-stderr.txt; \
  echo build_exit=$?; timeout 120 /work/driver-as-is > /work/out-pass1.txt 2>/work/err-pass1.txt; \
  echo run_exit=$?' > "$E/original-attempt.log" 2>&1
grep -E '^(build|run)_exit=' "$E/original-attempt.log"
grep -qx 'build_exit=0' "$E/original-attempt.log" && grep -qx 'run_exit=0' "$E/original-attempt.log" || { echo G1-FAILED; exit 1; }
cp "$SCRATCH/run1/RES" "$E/pass1-RES.txt" || exit 1
cp "$SCRATCH/build1-stderr.txt" "$E/build1-stderr.txt" || true
cp "$SCRATCH/err-pass1.txt" "$E/pass1-stderr.txt" || true

echo "== pass 2: clean unpack from the same archive bytes, gfortran -O0, separate directory"
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/pass2 /work/run2; mkdir -p /work/pass2'
tools/sandbox.sh "$ID" -- sh -c 'set -e; mkdir -p /work/run2; export PATH=/work/env/bin:$PATH; \
  python3 /work/shar_unpack.py /work/pre/770.shar /work/pass2/unpacked > /work/pass2/unpack.log; \
  cd /work/pass2/unpacked/Drivers/Dp; cp data1 data2 /work/run2/; cd /work/run2; \
  gfortran -O0 -o /work/driver-pass2 /work/pass2/unpacked/Drivers/Dp/driver.f \
    /work/pass2/unpacked/Src/Dp/src.f > /work/build2-stdout.txt 2>/work/build2-stderr.txt; \
  echo build_exit=$? > /work/pass2-run.log; \
  timeout 120 /work/driver-pass2 > /work/out-pass2.txt 2>/work/err-pass2.txt; \
  echo run_exit=$? >> /work/pass2-run.log; \
  cp /work/pre/unpacked/Drivers/Dp/RES /work/reference-RES.txt; \
  sha256sum /work/reference-RES.txt /work/run2/RES > /work/pass2-sha.txt' > "$E/pass2-unpack.log" 2>&1 || { echo PASS2-FAILED; exit 1; }
cat "$E/pass2-unpack.log" | grep -E '^(unpacked|d708ce22.*RES)$'
grep -qx 'build_exit=0' "$SCRATCH/pass2-run.log" && grep -qx 'run_exit=0' "$SCRATCH/pass2-run.log" || { echo PASS2-RUN-FAILED; exit 1; }
cp "$SCRATCH/pass2-run.log" "$E/pass2-run.log"
cp "$SCRATCH/run2/RES" "$E/pass2-RES.txt" || exit 1
cp "$SCRATCH/build2-stderr.txt" "$E/build2-stderr.txt" || true
cp "$SCRATCH/err-pass2.txt" "$E/pass2-stderr.txt" || true

echo "== compare both passes with the authors' shipped RES"
diff "$E/pass1-RES.txt" "$E/reference/RES.txt" > "$E/diff-pass1-vs-reference.txt"; echo "pass1_diff_exit=$?"
diff "$E/pass2-RES.txt" "$E/reference/RES.txt" > "$E/diff-pass2-vs-reference.txt"; echo "pass2_diff_exit=$?"
diff "$E/pass1-RES.txt" "$E/pass2-RES.txt" > "$E/diff-pass1-vs-pass2.txt"; echo "passes_diff_exit=$?"

echo "== value: EXAMPLE 1 D(0) printed by the shipped driver"
python3 -I - "$E/pass1-RES.txt" "$E/pass2-RES.txt" "$NAME" <<'PY' | tee "$E/values.txt"
import re, sys
values = []
for path in sys.argv[1:3]:
    text = open(path, encoding="utf-8").read()
    marker = "VALUES OF THE FIRST DERIVATIVES AT THE KNOTS"
    if marker not in text:
        raise SystemExit(f"missing derivative table in {path}")
    section = text.split(marker, 1)[1]
    match = re.search(r"^ *0 +(-?\d+\.\d+) *$", section, re.M)
    if not match:
        raise SystemExit(f"cannot read D(0) in {path}")
    values.append(float(match.group(1)))
if values[0] != values[1]:
    raise SystemExit(f"passes disagree: {values}")
print(f"VALUE {sys.argv[3]} {values[0]:.9f}")
PY
grep -q '^VALUE ' "$E/values.txt" || { echo VALUE-FAILED; exit 1; }
echo "== done; scratch at $SCRATCH"
