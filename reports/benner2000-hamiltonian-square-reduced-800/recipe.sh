#!/usr/bin/env bash
# Rebuilds and reruns the TOMS 800 (Benner, Byers & Barth 2000) shipped-reference claim.
#
# Fetch (the only network step, inside the sandbox): www.netlib.org/toms/800.gz, sha256
# checked against the queue entry, gunzipped to /work/pre/800.shar. The shell archive is
# NEVER executed: impl/shar_unpack.py parses its heredocs and copies their bytes verbatim
# into Fortran77/Dp/Drivers and Fortran77/Dp/Src. LAPACK, BLAS and gfortran are installed
# into /work/env with micromamba if the scratch directory is empty (as in a clean replay).
#
# G1 original attempt: the authors' PackingList prescribes driver1.f @Src, stdin=data1,
# stdout=res1, and SrcLibs:lapack blas. The recipe builds exactly that pair with
# gfortran -O2 -llapack -lblas and runs it with data1 as stdin. No source is patched.
#
# G3: pass 1 is that documented build; pass 2 unpacks the same archive bytes afresh and
# builds with -O0 in a separate directory. Both print the claimed first eigenvalue real
# part. Signed-zero differences on the other eigenvalues are visible in the diff files.
set -uo pipefail
ID=benner2000-hamiltonian-square-reduced-800
URL=https://www.netlib.org/toms/800.gz
SHA=6c4266e7cda76be3cc3ca65ab26292eb9ada07cea2a71fcbd45efbca20ded231
SHAR_SHA=5e2e2645bbcde91a83b33a4f6a5dc48cdbd327aa246535399f9b9f8150073303
REF_SHA=054d2a28c45de3d8813dfb7c47c35c75665123595e04866c99979a19d4044b95
SRC_SHA=48ad7323c95215091d9e4efaaea2278a91df40210ee9aeac78b1b9faf4cd98b7
NAME='first eigenvalue real part, DHABL/DHASRD/DHAEVS example (res1)'
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E/reference" "$SCRATCH"
cp "$here/impl/shar_unpack.py" "$SCRATCH/shar_unpack.py"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: 800.gz (sha256 checked), gunzip to 800.shar; gfortran + LAPACK/BLAS in /work/env if missing"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; mkdir -p /work/pre; cd /work/pre; \
  curl -fsSL -o /work/800.gz '$URL'; echo '$SHA  /work/800.gz' | sha256sum -c -; \
  gzip -dc /work/800.gz > /work/pre/800.shar; \
  echo '$SHAR_SHA  /work/pre/800.shar' | sha256sum -c -; \
  if ! test -x /work/env/bin/gfortran; then \
    curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; \
    mkdir -p /work/bin; tar -xjf /work/mm.tar.bz2 -C /work bin/micromamba; \
    /work/bin/micromamba create -y -q -p /work/env -r /work/mamba -c conda-forge gfortran lapack blas; \
  fi; \
  /work/env/bin/gfortran --version | head -1 > /work/gfortran-version.txt; \
  echo '$SHAR_SHA  /work/pre/800.shar' > /work/checked-sha.txt" || { echo FETCH-FAILED; exit 1; }
cp "$SCRATCH/gfortran-version.txt" "$E/gfortran-version.txt"
cp "$SCRATCH/checked-sha.txt" "$E/checked-sha.txt"
cat "$E/gfortran-version.txt" "$E/checked-sha.txt"

echo "== unpack with a text parser (never execute the shell archive)"
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/pre/unpacked'
tools/sandbox.sh "$ID" -- python3 /work/shar_unpack.py /work/pre/800.shar /work/pre/unpacked > "$E/unpack.log" 2>&1
cat "$E/unpack.log"
cp "$SCRATCH/pre/unpacked/Fortran77/Dp/Drivers/res1" "$E/reference/res1.txt"
echo "$REF_SHA  $E/reference/res1.txt" | sha256sum -c - || exit 1
echo "$SRC_SHA  $SCRATCH/pre/unpacked/Fortran77/Dp/Src/src.f" | sha256sum -c - || exit 1
cat "$E/reference/res1.txt"

echo "== G1 original attempt: the authors' documented build and driver"
tools/sandbox.sh "$ID" -- sh -c 'export PATH=/work/env/bin:$PATH LD_LIBRARY_PATH=/work/env/lib; \
  cd /work/pre/unpacked/Fortran77/Dp/Drivers && \
  gfortran -O2 -o /work/driver-as-is driver1.f ../Src/src.f -llapack -lblas; \
  echo build_exit=$?; timeout 120 /work/driver-as-is < data1 > /work/out-pass1.txt 2>/work/err-pass1.txt; \
  echo run_exit=$?' > "$E/original-attempt.log" 2>&1
grep -E '^(build|run)_exit=' "$E/original-attempt.log"
grep -qx 'build_exit=0' "$E/original-attempt.log" && grep -qx 'run_exit=0' "$E/original-attempt.log" || { echo G1-FAILED; exit 1; }
cp "$SCRATCH/out-pass1.txt" "$E/pass1-stdout.txt" || exit 1
cp "$SCRATCH/err-pass1.txt" "$E/pass1-stderr.txt" || true

echo "== pass 2: clean unpack from the same archive bytes, gfortran -O0, separate directory"
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/pass2/unpacked'
tools/sandbox.sh "$ID" -- sh -c 'export PATH=/work/env/bin:$PATH LD_LIBRARY_PATH=/work/env/lib; \
  python3 /work/shar_unpack.py /work/pre/800.shar /work/pass2/unpacked && \
  cd /work/pass2/unpacked/Fortran77/Dp/Drivers && \
  gfortran -O0 -o /work/driver-pass2 driver1.f ../Src/src.f -llapack -lblas; \
  echo build_exit=$?; timeout 120 /work/driver-pass2 < data1 > /work/out-pass2.txt 2>/work/err-pass2.txt; \
  echo run_exit=$?' > "$E/pass2-run.log" 2>&1
grep -E '^(build|run)_exit=' "$E/pass2-run.log"
grep -qx 'build_exit=0' "$E/pass2-run.log" && grep -qx 'run_exit=0' "$E/pass2-run.log" || { echo PASS2-FAILED; exit 1; }
cp "$SCRATCH/out-pass2.txt" "$E/pass2-stdout.txt" || exit 1
cp "$SCRATCH/err-pass2.txt" "$E/pass2-stderr.txt" || true

echo "== compare both passes with the authors' shipped res1"
diff "$E/pass1-stdout.txt" "$E/reference/res1.txt" > "$E/diff-pass1-vs-reference.txt"; echo "pass1_diff_exit=$?"
diff "$E/pass2-stdout.txt" "$E/reference/res1.txt" > "$E/diff-pass2-vs-reference.txt"; echo "pass2_diff_exit=$?"
diff "$E/pass1-stdout.txt" "$E/pass2-stdout.txt" > "$E/diff-pass1-vs-pass2.txt"; echo "passes_diff_exit=$?"

echo "== value: first eigenvalue real part printed by the shipped driver"
python3 -I - "$E/pass1-stdout.txt" "$E/pass2-stdout.txt" "$NAME" <<'PY' | tee "$E/values.txt"
import re, sys

def value(path):
    lines = open(path, encoding="utf-8").read().splitlines()
    i = next(i for i, s in enumerate(lines) if "The eigenvalues are" in s)
    m = re.search(r"([-+]?\d+\.\d+)\s*\+\s*\(", lines[i + 1])
    if not m:
        raise SystemExit(f"no eigenvalue real part in {path}: {lines[i + 1]!r}")
    return float(m.group(1))

a, b = value(sys.argv[1]), value(sys.argv[2])
if a != b:
    raise SystemExit(f"passes disagree: {a} vs {b}")
print(f"VALUE {sys.argv[3]} {a:.4f}")
PY
echo "== done; scratch at $SCRATCH"
