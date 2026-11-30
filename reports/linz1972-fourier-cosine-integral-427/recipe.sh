#!/usr/bin/env bash
# Rebuilds and reruns the TOMS 427 (Linz 1972) shipped-reference claim.
#
# The only network step fetches www.netlib.org/toms/427.gz inside the sandbox
# and checks the sha256 registered by the scout. The gunzipped file is a shell
# archive that is NEVER executed: impl/shar_unpack.py parses its ``cd`` and
# ``cat << "SHAR_EOF" > 'NAME'`` constructs and copies the heredoc bytes
# verbatim. gfortran is installed into /work/env with micromamba when the
# scratch directory is empty (as in a clean replay).
#
# G1 uses the authors' unchanged Fortran/Sp/Drivers/driver.f with their
# Fortran/Sp/Src/src.f and prints to stdout, as their Makefile's Res target
# does. Pass 2 unpacks the same archive bytes afresh and builds with -O0.
set -uo pipefail
ID=linz1972-fourier-cosine-integral-427
URL=https://www.netlib.org/toms/427.gz
SHA=a8f57b8577622d980335a9537488bd3b4f4c3de1697c28f448a55c711e03d7e4
SHAR_SHA=bbf9151c099a43fa8489c3421666d5562502f159bec2cb921e1ca57c41068bcc
REF_SHA=6a234cb699e95b7fa65222417b014d7032ca4ad715b0265a2d3a6c9ecf76e16b
DRIVER_SHA=502916cfb0b7ef97a4ea75b5850f24e7af13ce78436aeb2b75428106421a054a
SRC_SHA=edd38813a6affd778d6831cc508cebad80356c4af2d65235d4b75d18baddc6f6
NAME='TEST01 W=1 T=5 VALUE (shipped res)'
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E/reference" "$SCRATCH"
cp "$here/impl/shar_unpack.py" "$SCRATCH/shar_unpack.py"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: 427.gz (sha256 checked), gunzip to 427.shar; gfortran in /work/env if missing"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; mkdir -p /work/pre; cd /work/pre; \
  curl -fsSL -o /work/427.gz '$URL'; echo '$SHA  /work/427.gz' | sha256sum -c -; \
  gzip -dc /work/427.gz > /work/pre/427.shar; \
  echo '$SHAR_SHA  /work/pre/427.shar' | sha256sum -c -; \
  if ! test -x /work/env/bin/gfortran; then \
    curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; \
    mkdir -p /work/bin; tar -xjf /work/mm.tar.bz2 -C /work bin/micromamba; \
    /work/bin/micromamba create -y -q -p /work/env -r /work/mamba -c conda-forge gfortran; \
  fi; \
  /work/env/bin/gfortran --version | head -1 > /work/gfortran-version.txt; \
  echo '$SHAR_SHA  /work/pre/427.shar' > /work/checked-sha.txt" || { echo FETCH-FAILED; exit 1; }
cp "$SCRATCH/gfortran-version.txt" "$E/gfortran-version.txt"
cp "$SCRATCH/checked-sha.txt" "$E/checked-sha.txt"
cat "$E/gfortran-version.txt" "$E/checked-sha.txt"

echo "== unpack with a text parser (never execute the shell archive)"
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/pre/unpacked /work/pass2 /work/run1 /work/run2'
tools/sandbox.sh "$ID" -- python3 /work/shar_unpack.py /work/pre/427.shar /work/pre/unpacked > "$E/unpack.log" 2>&1 || { echo UNPACK-FAILED; exit 1; }
cat "$E/unpack.log"
cp "$SCRATCH/pre/unpacked/Fortran/Sp/Drivers/res" "$E/reference/res.txt"
echo "$REF_SHA  $E/reference/res.txt" | sha256sum -c - || exit 1
echo "$DRIVER_SHA  $SCRATCH/pre/unpacked/Fortran/Sp/Drivers/driver.f" | sha256sum -c - || exit 1
echo "$SRC_SHA  $SCRATCH/pre/unpacked/Fortran/Sp/Src/src.f" | sha256sum -c - || exit 1

echo "== G1 original attempt: the authors' documented build and driver"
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
  python3 /work/shar_unpack.py /work/pre/427.shar /work/pass2/unpacked > /work/pass2/unpack.log; \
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

echo "== compare both passes with the authors' shipped res"
diff "$E/pass1-output.txt" "$E/reference/res.txt" > "$E/diff-pass1-vs-reference.txt"; echo "pass1_diff_exit=$?"
diff "$E/pass2-output.txt" "$E/reference/res.txt" > "$E/diff-pass2-vs-reference.txt"; echo "pass2_diff_exit=$?"
diff "$E/pass1-output.txt" "$E/pass2-output.txt" > "$E/diff-pass1-vs-pass2.txt"; echo "passes_diff_exit=$?"

echo "== value: TEST01 W=1 T=5 VALUE printed by the shipped driver"
python3 -I - "$E/pass1-output.txt" "$E/pass2-output.txt" "$E/reference/res.txt" "$NAME" <<'PY' | tee "$E/values.txt"
import sys


def value(path):
    text = open(path, encoding="utf-8").read()
    section = text.split("TEST01:", 1)[1].split("TEST02:", 1)[0]
    hits = []
    for row in [line.split() for line in section.splitlines()]:
        if len(row) < 3:
            continue
        try:
            first, second = float(row[0]), float(row[1])
        except ValueError:
            continue
        if first == 1.0 and second == 5.0:
            hits.append(row)
    if len(hits) != 1:
        raise SystemExit(f"{path}: expected one W=1 T=5 row, found {len(hits)}")
    return float(hits[0][2])


ours, pass2, reference = (value(p) for p in sys.argv[1:4])
if ours != pass2 or ours != reference:
    raise SystemExit(f"values disagree: {ours}, {pass2}, {reference}")
print(f"VALUE {sys.argv[4]} {ours:.6f}")
PY
grep -q '^VALUE ' "$E/values.txt" || { echo VALUE-FAILED; exit 1; }
echo "== done; scratch at $SCRATCH"
