#!/usr/bin/env bash
set -euo pipefail
ID=kong2014-pyrosequencing-frlm-u9
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
W="/mnt/mishe-scratch/reproducibility-tail/$ID"
mkdir -p "$W"
cp "$here/impl/coefficient.py" "$W/coefficient.py"
LOG="${LOG:-$here/evidence/recipe-run.log}"
exec > >(tee "$LOG") 2>&1
printf 'python: '; tools/sandbox.sh "$ID" -- python3 --version
for i in 1 2; do
  echo "== exact-rational coefficient run $i"
  tools/sandbox.sh "$ID" -- python3 /work/coefficient.py
done
value="$(grep '^VALUE FRLM normalization coefficient u(9) ' "$LOG" | tail -1 | awk '{print $NF}')"
echo "VALUE FRLM normalization coefficient u(9) $value"
