#!/usr/bin/env bash
set -euo pipefail
ID=voutier2010-normal-quantile-tail-error
here="$(cd "$(dirname "$0")" && pwd)"
E="$here/evidence"
SCRATCH="/mnt/mishe-scratch/reproducibility-tail/$ID"
mkdir -p "$SCRATCH" "$E"
LOG="${LOG:-$E/recipe-run.log}"
exec > >(tee "$LOG") 2>&1
cp "$here/impl/quantile_error.py" "$SCRATCH/quantile_error.py"
tools/sandbox.sh "$ID" -- bash -lc '
set -euo pipefail
python3 --version
python3 /work/quantile_error.py
'
