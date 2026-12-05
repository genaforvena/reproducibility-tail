#!/usr/bin/env bash
set -euo pipefail
ID=carlini2011-contingency-max-adjusted-residual
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
W="/mnt/mishe-scratch/reproducibility-tail/$ID"
LOG="${LOG:-$here/evidence/recipe-run.log}"
mkdir -p "$(dirname "$LOG")"
exec > >(tee "$LOG") 2>&1
rm -rf "$W"
mkdir -p "$W"
cp "$here/impl/adjusted_residual.py" "$W/adjusted_residual.py"
cd "$root"
tools/sandbox.sh "$ID" -- bash -c 'set -euo pipefail; test "$(python3 --version)" = "Python 3.12.3"; python3 --version; python3 /work/adjusted_residual.py'
