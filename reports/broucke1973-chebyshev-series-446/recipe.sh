#!/usr/bin/env bash
# Rebuilds and reruns the TOMS 446 (Broucke 1973) shipped-reference claim.
#
# The only network step fetches www.netlib.org/toms/446.gz inside the sandbox
# and checks the sha256 registered by the scout. The gunzipped file is a shell
# archive that is NEVER executed: impl/shar_unpack.py interprets only its cd
# and cat-heredoc commands and copies the heredoc bytes verbatim. gfortran is
# installed into /work/env with micromamba when the scratch directory is empty
# (as in a clean replay).
#
# G1 uses the authors' unchanged Fortran/Sp/Drivers/driver.f with their
# Fortran/Sp/Src/src.f and prints to stdout, as their Makefile's Res target
# does. Pass 2 unpacks the same archive bytes afresh and builds with -O0.
# The shipped res differs from modern output in signed zeros and trailing
# spaces; the registered claim is the numeric TEST01 cos(x) coefficient,
# parsed from the authors' reference, pass 1 and pass 2 and required equal.
set -uo pipefail
ID=broucke1973-chebyshev-series-446
URL=https://www.netlib.org/toms/446.gz
SHA=77466d9b92f71be0d34c00699997ea7ea8c827333f9ceb96588771f680622f0d
SHAR_SHA=71e1f3ad8666522ed67d5ebdc73e68c8904e61662d4645404fd63d10738df5ea
REF_SHA=3c040961b3a50c08b85a3f5383a61b1998916300dca35620714658a0ab17bf50
DRIVER_SHA=2c9b0074a5cb3bbe06e8059897769f2ff5b26f94b3eea2c1893ed6d4bb291707
SRC_SHA=642bd3aecd2c261960c7365f8bb1e7222fee965c94b3cb31b7bef3845ca5fd1d
NAME='TEST01 cos(x) Chebyshev coefficient 0 (shipped res)'
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E/reference" "$SCRATCH"
cp "$here/impl/shar_unpack.py" "$SCRATCH/shar_unpack.py"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: 446.gz (sha256 checked), gunzip to 446.shar; gfortran in /work/env if missing"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; mkdir -p /work/pre /work/bin; cd /work/pre; \
  curl -fsSL -o /work/446.gz '$URL'; echo '$SHA  /work/446.gz' | sha256sum -c -; \
  gzip -dc /work/446.gz > /work/pre/446.shar; \
  echo '$SHAR_SHA  /work/pre/446.shar' | sha256sum -c -; \
  wc -c /work/446.gz /work/pre/446.shar > /work/fetched-sizes.txt; \
  if ! test -x /work/env/bin/gfortran; then \
    curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; \
    tar -xjf /work/mm.tar.bz2 -C /work bin/micromamba; \
    /work/bin/micromamba create -y -q -p /work/env -r /work/mamba -c conda-forge gfortran; \
  fi; \
  /work/env/bin/gfortran --version | head -1 > /work/gfortran-version.txt; \
  echo '$SHAR_SHA  /work/pre/446.shar' > /work/checked-sha.txt" || { echo FETCH-FAILED; exit 1; }
cp "$SCRATCH/gfortran-version.txt" "$E/gfortran-version.txt"
cp "$SCRATCH/checked-sha.txt" "$E/checked-sha.txt"
cp "$SCRATCH/fetched-sizes.txt" "$E/fetched-sizes.txt"
cat "$E/gfortran-version.txt" "$E/checked-sha.txt" "$E/fetched-sizes.txt"

echo "== unpack with a text parser (never execute the shell archive)"
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/pre/unpacked /work/pass2 /work/run1 /work/run2'
tools/sandbox.sh "$ID" -- python3 /work/shar_unpack.py /work/pre/446.shar /work/pre/unpacked > "$E/unpack.log" 2>&1 || { echo UNPACK-FAILED; exit 1; }
cat "$E/unpack.log"
cp "$SCRATCH/pre/unpacked/Fortran/Sp/Drivers/res" "$E/reference/res.txt"
echo "$REF_SHA  $E/reference/res.txt" | sha256sum -c - || exit 1
echo "$DRIVER_SHA  $SCRATCH/pre/unpacked/Fortran/Sp/Drivers/driver.f" | sha256sum -c - || exit 1
echo "$SRC_SHA  $SCRATCH/pre/unpacked/Fortran/Sp/Src/src.f" | sha256sum -c - || exit 1

echo "== G1 original attempt: the authors' documented sources built and run unchanged"
tools/sandbox.sh "$ID" -- sh -c 'set -e; mkdir -p /work/run1; export PATH=/work/env/bin:$PATH; cd /work/run1; \
  gfortran -O2 -o /work/driver-as-is /work/pre/unpacked/Fortran/Sp/Drivers/driver.f \
    /work/pre/unpacked/Fortran/Sp/Src/src.f > /work/build1-stdout.txt 2>/work/build1-stderr.txt; \
  echo build_exit=$?; timeout 120 /work/driver-as-is > /work/out-pass1.txt 2>/work/err-pass1.txt; \
  echo run_exit=$?' > "$E/original-attempt.log" 2>&1
grep -E '^(build|run)_exit=' "$E/original-attempt.log"
grep -qx 'build_exit=0' "$E/original-attempt.log" && grep -qx 'run_exit=0' "$E/original-attempt.log" || { echo G1-FAILED; exit 1; }
cp "$SCRATCH/out-pass1.txt" "$E/pass1-output.txt" || exit 1
cp "$SCRATCH/build1-stderr.txt" "$E/build1-stderr.txt" || true
cp "$SCRATCH/err-pass1.txt" "$E/pass1-stderr.txt" || true

echo "== pass 2: clean unpack of the same archive bytes, gfortran -O0, separate directory"
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/pass2 /work/run2; mkdir -p /work/pass2'
tools/sandbox.sh "$ID" -- sh -c 'set -e; mkdir -p /work/run2; export PATH=/work/env/bin:$PATH; \
  python3 /work/shar_unpack.py /work/pre/446.shar /work/pass2/unpacked > /work/pass2/unpack.log; \
  cd /work/run2; \
  gfortran -O0 -o /work/driver-pass2 /work/pass2/unpacked/Fortran/Sp/Drivers/driver.f \
    /work/pass2/unpacked/Fortran/Sp/Src/src.f > /work/build2-stdout.txt 2>/work/build2-stderr.txt; \
  echo build_exit=$? > /work/pass2-run.log; \
  timeout 120 /work/driver-pass2 > /work/out-pass2.txt 2>/work/err-pass2.txt; \
  echo run_exit=$? >> /work/pass2-run.log' > "$E/pass2-unpack.log" 2>&1 || { echo PASS2-FAILED; exit 1; }
cat "$E/pass2-unpack.log"
grep -qx 'build_exit=0' "$SCRATCH/pass2-run.log" && grep -qx 'run_exit=0' "$SCRATCH/pass2-run.log" || { echo PASS2-RUN-FAILED; exit 1; }
cp "$SCRATCH/pass2-run.log" "$E/pass2-run.log"
cp "$SCRATCH/out-pass2.txt" "$E/pass2-output.txt" || exit 1
cp "$SCRATCH/build2-stderr.txt" "$E/build2-stderr.txt" || true
cp "$SCRATCH/err-pass2.txt" "$E/pass2-stderr.txt" || true

echo "== compare both passes with the authors' shipped res (byte-level evidence)"
diff "$E/pass1-output.txt" "$E/reference/res.txt" > "$E/diff-pass1-vs-reference.txt"; echo "pass1_diff_exit=$?"
diff "$E/pass2-output.txt" "$E/reference/res.txt" > "$E/diff-pass2-vs-reference.txt"; echo "pass2_diff_exit=$?"
diff "$E/pass1-output.txt" "$E/pass2-output.txt" > "$E/diff-pass1-vs-pass2.txt"; echo "passes_diff_exit=$?"

echo "== value: TEST01 cos(x) coefficient 0, parsed from reference and both runs"
python3 -I - "$E/reference/res.txt" "$E/pass1-output.txt" "$E/pass2-output.txt" "$NAME" <<'PY' | tee "$E/values.txt"
import re
import sys


def coefficient(path):
    text = open(path, encoding="utf-8").read()
    section = text.split("TEST01", 1)[1].split("TEST02", 1)[0]
    rows = []
    for line in section.splitlines():
        tokens = [t for t in line.split() if re.fullmatch(r"-?\d+\.\d+", t)]
        if len(tokens) == 5:
            rows.append(tokens)
    if not rows:
        raise SystemExit(f"{path}: no TEST01 numeric row")
    return float(rows[0][1])


reference, ours, pass2 = (coefficient(p) for p in sys.argv[1:4])
if ours != pass2 or ours != reference:
    raise SystemExit(f"values disagree: reference={reference}, pass1={ours}, pass2={pass2}")
print(f"VALUE {sys.argv[4]} {ours:.4f}")
PY
grep -q '^VALUE ' "$E/values.txt" || { echo VALUE-FAILED; exit 1; }
echo "== done; scratch at $SCRATCH"
