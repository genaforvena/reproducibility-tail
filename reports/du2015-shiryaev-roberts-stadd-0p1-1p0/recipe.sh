#!/usr/bin/env bash
set -euo pipefail
ID=du2015-shiryaev-roberts-stadd-0p1-1p0
here="$(cd "$(dirname "$0")" && pwd)"
W="/mnt/mishe-scratch/reproducibility-tail/$ID"
LOG="${LOG:-$here/evidence/recipe-run.log}"
mkdir -p "$(dirname "$LOG")"
exec > >(tee "$LOG") 2>&1
rm -rf "$W"
mkdir -p "$W"
cp "$here/impl/stadd_mc.py" "$W/stadd_mc.py"
tools/sandbox.sh "$ID" -- python3 /work/stadd_mc.py
