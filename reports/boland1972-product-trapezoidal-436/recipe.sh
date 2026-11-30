#!/usr/bin/env bash
# Rebuilds and reruns the TOMS 436 (Boland 1972) shipped-reference claim.
#
# Fetch (the only network step, inside the sandbox): www.netlib.org/toms/436.gz, sha256
# checked against the queue entry, gunzipped to /work/pre/436.shar. The shell archive is
# NEVER executed: impl/shar_unpack.py parses its heredocs and copies their bytes verbatim
# into Fortran/Dp/Drivers and Fortran/Dp/Src. gfortran is installed into /work/env with
# micromamba if the scratch directory is empty (as in a clean replay).
#
# G1 original attempt: the authors' Makefile builds driver from driver.f and src.f and
# writes Res with ./driver. The recipe builds exactly that pair, unchanged, with
# gfortran -O2 and runs it. No source is patched.
#
# G3: pass 1 is that build; pass 2 unpacks the same archive bytes afresh and builds with
# -O0 in a separate directory. Both print the claimed TEST01 N=10 VINT value.
set -uo pipefail
ID=boland1972-product-trapezoidal-436
URL=https://www.netlib.org/toms/436.gz
SHA=1cfe373ad36d7d0accdf885be9ff8fbcbe4483eec4fedf61fa5262a6b3898bdb
SHAR_SHA=ffe0384563098fb9752913ba647f1d103fdfac378eeddb9c344e4d724568f9da
REF_SHA=2a9e1a5f0896bbf103b0a47575bb2cf975950b96b86ee096e3ef1784f94a9794
SRC_SHA=8b234af925daff5740a0a5bb5380a153db80fe5955ec0398170061ef02f081f6
DRIVER_SHA=53d77f5a13da30c2ace8d6e191d8028716f532028b94b7b917fc509c13f329c5
NAME='TEST01 N=10 VINT (shipped res)'
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E/reference" "$SCRATCH"
cp "$here/impl/shar_unpack.py" "$SCRATCH/shar_unpack.py"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: 436.gz (sha256 checked), gunzip to 436.shar; gfortran in /work/env if missing"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; mkdir -p /work/pre; cd /work/pre; \
  curl -fsSL -o /work/436.gz '$URL'; echo '$SHA  /work/436.gz' | sha256sum -c -; \
  gzip -dc /work/436.gz > /work/pre/436.shar; \
  echo '$SHAR_SHA  /work/pre/436.shar' | sha256sum -c -; \
  if ! test -x /work/env/bin/gfortran; then \
    curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; \
    mkdir -p /work/bin; tar -xjf /work/mm.tar.bz2 -C /work bin/micromamba; \
    /work/bin/micromamba create -y -q -p /work/env -r /work/mamba -c conda-forge gfortran; \
  fi; \
  /work/env/bin/gfortran --version | head -1 > /work/gfortran-version.txt; \
  echo '$SHAR_SHA  /work/pre/436.shar' > /work/checked-sha.txt" || { echo FETCH-FAILED; exit 1; }
cp "$SCRATCH/gfortran-version.txt" "$E/gfortran-version.txt"
cp "$SCRATCH/checked-sha.txt" "$E/checked-sha.txt"
cat "$E/gfortran-version.txt" "$E/checked-sha.txt"

echo "== unpack with a text parser (never execute the shell archive)"
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/pre/unpacked'
tools/sandbox.sh "$ID" -- python3 /work/shar_unpack.py /work/pre/436.shar /work/pre/unpacked > "$E/unpack.log" 2>&1 || { echo UNPACK-FAILED; exit 1; }
cat "$E/unpack.log"
cp "$SCRATCH/pre/unpacked/Fortran/Dp/Drivers/res" "$E/reference/res.txt"
echo "$REF_SHA  $E/reference/res.txt" | sha256sum -c - || exit 1
echo "$SRC_SHA  $SCRATCH/pre/unpacked/Fortran/Dp/Src/src.f" | sha256sum -c - || exit 1
echo "$DRIVER_SHA  $SCRATCH/pre/unpacked/Fortran/Dp/Drivers/driver.f" | sha256sum -c - || exit 1

echo "== G1 original attempt: the authors' documented build and driver"
tools/sandbox.sh "$ID" -- sh -c 'export PATH=/work/env/bin:$PATH; \
  cd /work/pre/unpacked/Fortran/Dp/Drivers && \
  gfortran -O2 -o /work/driver-as-is driver.f ../Src/src.f; \
  echo build_exit=$?; timeout 120 /work/driver-as-is > /work/out-pass1.txt 2>/work/err-pass1.txt; \
  echo run_exit=$?' > "$E/original-attempt.log" 2>&1
grep -E '^(build|run)_exit=' "$E/original-attempt.log"
grep -qx 'build_exit=0' "$E/original-attempt.log" && grep -qx 'run_exit=0' "$E/original-attempt.log" || { echo G1-FAILED; exit 1; }
cp "$SCRATCH/out-pass1.txt" "$E/pass1-stdout.txt" || exit 1
cp "$SCRATCH/err-pass1.txt" "$E/pass1-stderr.txt" || true

echo "== pass 2: clean unpack from the same archive bytes, gfortran -O0, separate directory"
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/pass2/unpacked'
tools/sandbox.sh "$ID" -- sh -c 'set -e; export PATH=/work/env/bin:$PATH; \
  python3 /work/shar_unpack.py /work/pre/436.shar /work/pass2/unpacked >/dev/null; \
  cd /work/pass2/unpacked/Fortran/Dp/Drivers && \
  gfortran -O0 -o /work/driver-pass2 driver.f ../Src/src.f; \
  echo build_exit=$?; timeout 120 /work/driver-pass2 > /work/out-pass2.txt 2>/work/err-pass2.txt; \
  echo run_exit=$?' > "$E/pass2-run.log" 2>&1
grep -E '^(build|run)_exit=' "$E/pass2-run.log"
grep -qx 'build_exit=0' "$E/pass2-run.log" && grep -qx 'run_exit=0' "$E/pass2-run.log" || { echo PASS2-FAILED; exit 1; }
cp "$SCRATCH/out-pass2.txt" "$E/pass2-stdout.txt" || exit 1
cp "$SCRATCH/err-pass2.txt" "$E/pass2-stderr.txt" || true

echo "== compare both passes with the authors' shipped res"
diff "$E/pass1-stdout.txt" "$E/reference/res.txt" > "$E/diff-pass1-vs-reference.txt"; echo "pass1_diff_exit=$?"
diff "$E/pass2-stdout.txt" "$E/reference/res.txt" > "$E/diff-pass2-vs-reference.txt"; echo "pass2_diff_exit=$?"
diff "$E/pass1-stdout.txt" "$E/pass2-stdout.txt" > "$E/diff-pass1-vs-pass2.txt"; echo "passes_diff_exit=$?"

echo "== value: TEST01 N=10 VINT printed by the shipped driver"
python3 -I - "$E/pass1-stdout.txt" "$E/pass2-stdout.txt" "$NAME" <<'PY' | tee "$E/values.txt"
import re, sys

def value(path):
    lines = open(path, encoding="utf-8").read().splitlines()
    start = next(i for i, s in enumerate(lines) if s.strip() == "TEST01")
    stop = next(i for i, s in enumerate(lines) if s.strip() == "TEST02")
    hits = [re.match(r"^\s*10\s+([-+]?\d+\.\d+)\s*$", s) for s in lines[start:stop]]
    found = [m.group(1) for m in hits if m]
    if len(found) != 1:
        raise SystemExit(f"expected one TEST01 N=10 row in {path}, got {found}")
    return float(found[0])

a, b = value(sys.argv[1]), value(sys.argv[2])
if a != b:
    raise SystemExit(f"passes disagree: {a} vs {b}")
print(f"VALUE {sys.argv[3]} {a:.5f}")
PY
echo "== done; scratch at $SCRATCH"
