#!/usr/bin/env bash
# Clean rebuild and exhaustive reimplementation of the registered PCEP claim.
set -euo pipefail
ID=fouskakis2013-pcep-uscrime-x1
DATA_SHA=b4ab0338a2f9cf40bfd7db1b76562fb4a88747ee352be52d204af6fb2d10fd36
NUMPY_SHA=fd83c01228a688733f1ded5201c678f0c53ecc1006ffbc404db9f7a899ac6249
DATA_URL=https://vincentarelbundock.github.io/Rdatasets/csv/MASS/UScrime.csv
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
W=/mnt/mishe-scratch/reproducibility-tail/$ID
SANDBOX="$root/tools/sandbox.sh"
mkdir -p "$W"
cp "$here/impl/reproduce.py" "$W/reproduce.py"
cd "$root"
LOG="${LOG:-$root/reports/$ID/evidence/recipe-run.log}"
mkdir -p "$(dirname "$LOG")"
exec > >(tee "$LOG") 2>&1

echo '== fetch public MASS::UScrime data and pinned NumPy wheel'
"$SANDBOX" --fetch "$ID" -- sh -c "curl -fsSL '$DATA_URL' -o /work/UScrime.csv && python3 -m pip download --only-binary=:all: --no-deps --dest /work numpy==2.2.6"
echo "$DATA_SHA  $W/UScrime.csv" | sha256sum -c -
echo "$NUMPY_SHA  $W/numpy-2.2.6-cp312-cp312-manylinux_2_17_x86_64.manylinux2014_x86_64.whl" | sha256sum -c -

echo '== install offline and enumerate all 32768 models twice'
"$SANDBOX" "$ID" -- sh -c 'python3 -m pip install --no-index --no-deps --target /work/vendor /work/numpy-2.2.6-cp312-cp312-manylinux_2_17_x86_64.manylinux2014_x86_64.whl && export PYTHONPATH=/work/vendor && python3 --version && python3 -c "import numpy; print(\"NumPy\", numpy.__version__)" && python3 /work/reproduce.py && python3 /work/reproduce.py'
VALUE=$(grep -E '^VALUE PCEP posterior inclusion probability for X1 ' "$LOG" | tail -1 | awk '{print $NF}')
echo "VALUE PCEP posterior inclusion probability for X1 $VALUE"
