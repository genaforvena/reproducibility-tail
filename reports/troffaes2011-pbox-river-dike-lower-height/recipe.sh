#!/usr/bin/env bash
set -euo pipefail
ID=troffaes2011-pbox-river-dike-lower-height
here="$(cd "$(dirname "$0")" && pwd)"
E="$here/evidence"
SCRATCH="/mnt/mishe-scratch/reproducibility-tail/$ID"
mkdir -p "$SCRATCH" "$E"
LOG="${LOG:-$E/recipe-run.log}"
exec > >(tee "$LOG") 2>&1

cp "$here/impl/calc.py" "$here/impl/crosscheck.py" "$SCRATCH/"
tools/sandbox.sh "$ID" -- bash -lc '
set -euo pipefail
python3 --version
python3 /work/calc.py
python3 /work/crosscheck.py
'
