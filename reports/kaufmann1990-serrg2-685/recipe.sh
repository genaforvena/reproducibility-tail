#!/usr/bin/env bash
# Rebuild and run the registered TOMS EXAMPLE row using the pinned Netlib archive.
set -euo pipefail
ID=kaufmann1990-serrg2-685
URL=https://netlib.org/toms/685.gz
SHA=db8ae3b2c41913ead5ff83d0be7d2cefe41e489b3bb6c4a648e62fa0b626b0ec
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E" "$SCRATCH"
cd "$root"

tools/sandbox.sh --fetch "$ID" -- bash -c "set -e; \
  curl -fsSL -o /work/685.gz '$URL'; \
  echo '$SHA  /work/685.gz' | sha256sum -c -; \
  gzip -dc /work/685.gz > /work/685.f; \
  test -x /work/bin/micromamba || { \
    curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; \
    mkdir -p /work/mm; tar -xjf /work/mm.tar.bz2 -C /work/mm bin/micromamba; \
    cp /work/mm/bin/micromamba /work/bin/micromamba; \
  }; \
  test -x /work/env/bin/x86_64-conda-linux-gnu-gfortran || \
    /work/bin/micromamba create -y -q -r /work/mm/root -p /work/env -c conda-forge --override-channels 'gfortran=16.2.0'; \
  /work/env/bin/x86_64-conda-linux-gnu-gfortran --version" > "$E/fetch-and-pins.log" 2>&1

# G1: first try the authors' listing in one compile, with only required compiler flags.
if tools/sandbox.sh "$ID" -- bash -c \
  '/work/env/bin/x86_64-conda-linux-gnu-gfortran -std=legacy -fallow-argument-mismatch -c /work/685.f -o /work/original.o' \
  > "$E/original-attempt.log" 2>&1; then
  echo "original compile succeeded unexpectedly" >> "$E/original-attempt.log"
else
  echo "original compile failed as observed" >> "$E/original-attempt.log"
fi

# The helper only selects the authors' code and applies the FRMATI function-call fix.
python3 -I "$here/impl/prepare.py" "$SCRATCH/685.f" "$SCRATCH/patched-example.f"
sha256sum "$SCRATCH/patched-example.f" > "$E/patched-source.sha256"
tools/sandbox.sh "$ID" -- bash -c \
  '/work/env/bin/x86_64-conda-linux-gnu-gfortran -std=legacy -fallow-argument-mismatch -o /work/patched-example /work/patched-example.f' \
  > "$E/build.log" 2>&1

# The archive reads three integers in fixed-width 3I5 format; this is its registered row.
tools/sandbox.sh "$ID" -- bash -c \
  'printf "    2    5    1\n    0    0    0\n" | /work/patched-example' \
  > "$E/run.txt" 2>&1
python3 -I - "$E/run.txt" <<'PY'
import re, sys
text = open(sys.argv[1]).read()
m = re.search(r"^\s*1\s+2\s+33\s+([0-9.]+)[DE]([+-]?\d+)\s*$", text, re.M)
if not m:
    raise SystemExit("registered output row missing")
value = float(f"{m.group(1)}e{m.group(2)}")
print(f"VALUE Example1_order2_mesh33_uniform_max_error {value:.10g}")
PY
