#!/usr/bin/env bash
# Rebuilds and reruns the TOMS 751 (Renka 1996 TRIPACK) shipped-reference claim.
#
# The only network step fetches www.netlib.org/toms/751.gz inside the sandbox
# and checks the sha256 registered by the scout. The gunzipped file is a shell
# archive that is NEVER executed: impl/shar_unpack.py interprets only its cd
# and cat-heredoc commands and copies the heredoc bytes verbatim. gfortran is
# installed into /work/env with micromamba when the scratch directory is empty
# (as in a clean replay).
#
# G1 uses the authors' unchanged Drivers/Fortran77/Sp/driver.f with their
# Src/Fortran77/Sp/src.f. TRITEST writes its RES file in the working directory.
# Pass 2 unpacks the same archive bytes afresh and builds with -O0. The
# registered claim is the 'Maximum triangle aspect ratio' value in the authors'
# shipped RES, parsed from that reference, pass 1 and pass 2 and required equal.
set -uo pipefail
ID=renka1996-tripack-751
URL=https://www.netlib.org/toms/751.gz
SHA=d0ffe23c752698fc288affdba3efd2e4745661d4dee3fbdf277f2c04b33e436c
SHAR_SHA=3afdebc1ce3b1a903824156a2eb9cd2a04ff5f242f028bffb6a28bfc8bc67da3
REF_SHA=3e46d7d94355dd54828e6ce31d32317cc3293bbda738fc9d05ed8cb90367c381
DRIVER_SHA=a9f6606c38e808ae93088fe85d62a7ee1c1c67d0543314c40179c62c8e533b19
SRC_SHA=00bd9194721557f90904a6babed512250d735486dace520d39daae521f830cf5
NAME='Maximum triangle aspect ratio (shipped RES, TRITEST N=12)'
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E/reference" "$SCRATCH"
cp "$here/impl/shar_unpack.py" "$SCRATCH/shar_unpack.py"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: 751.gz (sha256 checked), gunzip to 751.shar; gfortran in /work/env if missing"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; mkdir -p /work/pre /work/bin; cd /work/pre; \
  curl -fsSL --max-time 120 -o /work/751.gz '$URL'; echo '$SHA  /work/751.gz' | sha256sum -c -; \
  gzip -dc /work/751.gz > /work/pre/751.shar; \
  echo '$SHAR_SHA  /work/pre/751.shar' | sha256sum -c -; \
  wc -c /work/751.gz /work/pre/751.shar > /work/fetched-sizes.txt; \
  if ! test -x /work/env/bin/gfortran; then \
    curl -fsSL --max-time 120 -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; \
    tar -xjf /work/mm.tar.bz2 -C /work bin/micromamba; \
    /work/bin/micromamba create -y -q -p /work/env -r /work/mamba -c conda-forge gfortran; \
  fi; \
  /work/env/bin/gfortran --version | head -1 > /work/gfortran-version.txt" || { echo FETCH-FAILED; exit 1; }
cp "$SCRATCH/fetched-sizes.txt" "$E/fetched-sizes.txt"
cp "$SCRATCH/gfortran-version.txt" "$E/gfortran-version.txt"
cat "$E/fetched-sizes.txt" "$E/gfortran-version.txt"

echo "== unpack with a text parser (never execute the shell archive)"
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/pre/unpacked /work/pass2 /work/run1 /work/run2'
tools/sandbox.sh "$ID" -- python3 /work/shar_unpack.py /work/pre/751.shar /work/pre/unpacked > "$E/unpack.log" 2>&1 || { echo UNPACK-FAILED; exit 1; }
cat "$E/unpack.log"
cp "$SCRATCH/pre/unpacked/Drivers/Fortran77/Sp/RES" "$E/reference/RES.txt"
echo "$REF_SHA  $E/reference/RES.txt" | sha256sum -c - || exit 1
echo "$DRIVER_SHA  $SCRATCH/pre/unpacked/Drivers/Fortran77/Sp/driver.f" | sha256sum -c - || exit 1
echo "$SRC_SHA  $SCRATCH/pre/unpacked/Src/Fortran77/Sp/src.f" | sha256sum -c - || exit 1

echo "== G1 original attempt: the authors' documented sources built and run unchanged"
tools/sandbox.sh "$ID" -- sh -c 'mkdir -p /work/run1; export PATH=/work/env/bin:$PATH; cd /work/run1; \
  gfortran -O2 -o /work/driver-as-is /work/pre/unpacked/Drivers/Fortran77/Sp/driver.f \
    /work/pre/unpacked/Src/Fortran77/Sp/src.f > /work/build1-stdout.txt 2>/work/build1-stderr.txt; \
  echo build_exit=$?; timeout 120 /work/driver-as-is > /work/out-pass1-stdout.txt 2>/work/err-pass1.txt; \
  echo run_exit=$?; cp /work/run1/RES /work/out-pass1-RES' > "$E/original-attempt.log" 2>&1
grep -E '^(build|run)_exit=' "$E/original-attempt.log"
grep -qx 'build_exit=0' "$E/original-attempt.log" && grep -qx 'run_exit=0' "$E/original-attempt.log" || { echo G1-FAILED; exit 1; }
cp "$SCRATCH/build1-stderr.txt" "$E/build1-stderr.txt" || true
cp "$SCRATCH/err-pass1.txt" "$E/pass1-stderr.txt" || true
cp "$SCRATCH/out-pass1-RES" "$E/pass1-RES.txt" || exit 1

echo "== pass 2: clean unpack of the same archive bytes, gfortran -O0, separate directory"
tools/sandbox.sh "$ID" -- sh -c 'mkdir -p /work/pass2 /work/run2; \
  python3 /work/shar_unpack.py /work/pre/751.shar /work/pass2/unpacked > /work/pass2/unpack.log 2>&1; \
  echo unpack_exit=$?; export PATH=/work/env/bin:$PATH; cd /work/run2; \
  gfortran -O0 -o /work/driver-pass2 /work/pass2/unpacked/Drivers/Fortran77/Sp/driver.f \
    /work/pass2/unpacked/Src/Fortran77/Sp/src.f > /work/build2-stdout.txt 2>/work/build2-stderr.txt; \
  echo build_exit=$?; timeout 120 /work/driver-pass2 > /work/out-pass2-stdout.txt 2>/work/err-pass2.txt; \
  echo run_exit=$?; cp /work/run2/RES /work/out-pass2-RES' > "$E/pass2-run.log" 2>&1
grep -E '^(unpack|build|run)_exit=' "$E/pass2-run.log"
grep -qx 'unpack_exit=0' "$E/pass2-run.log" && grep -qx 'build_exit=0' "$E/pass2-run.log" \
  && grep -qx 'run_exit=0' "$E/pass2-run.log" || { echo PASS2-FAILED; exit 1; }
cp "$SCRATCH/pass2/unpack.log" "$E/pass2-unpack.log" || true
cp "$SCRATCH/build2-stderr.txt" "$E/build2-stderr.txt" || true
cp "$SCRATCH/err-pass2.txt" "$E/pass2-stderr.txt" || true
cp "$SCRATCH/out-pass2-RES" "$E/pass2-RES.txt" || exit 1

echo "== compare both passes with the authors' shipped RES (byte-level evidence)"
diff "$E/reference/RES.txt" "$E/pass1-RES.txt" > "$E/diff-pass1-vs-reference.txt"; echo "pass1_diff_exit=$?"
diff "$E/reference/RES.txt" "$E/pass2-RES.txt" > "$E/diff-pass2-vs-reference.txt"; echo "pass2_diff_exit=$?"
diff "$E/pass1-RES.txt" "$E/pass2-RES.txt" > "$E/diff-pass1-vs-pass2.txt"; echo "passes_diff_exit=$?"

echo "== value: aspect ratio line, parsed from reference and both runs"
python3 -I - "$E/reference/RES.txt" "$E/pass1-RES.txt" "$E/pass2-RES.txt" "$NAME" <<'PY' | tee "$E/values.txt"
import re
import sys

pattern = re.compile(r"Maximum triangle aspect ratio\s*=\s*([-+]?[0-9.]+[EeDd][-+]?[0-9]+|[-+]?[0-9]+\.[0-9]+)")
values = []
for path in sys.argv[1:4]:
    lines = [line for line in open(path, encoding="utf-8", errors="replace")
             if pattern.search(line)]
    if len(lines) != 1:
        raise SystemExit(f"{path}: expected one aspect-ratio line, got {len(lines)}")
    values.append(float(pattern.search(lines[0]).group(1).replace("D", "E").replace("d", "e")))
if len(set(values)) != 1:
    raise SystemExit(f"aspect ratio disagrees across reference and passes: {values}")
print(f"VALUE {sys.argv[4]} {values[0]}")
PY
grep -q '^VALUE ' "$E/values.txt" || { echo VALUE-FAILED; exit 1; }
echo "== done; scratch at $SCRATCH"
