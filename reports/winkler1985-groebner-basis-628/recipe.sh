#!/usr/bin/env bash
set -euo pipefail
ID=winkler1985-groebner-basis-628
HERE=$(cd -- "$(dirname -- "$0")" && pwd)
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
rm -rf "$SCR"
mkdir -p "$SCR"
cp "$HERE/impl/groebner.py" "$SCR/groebner.py"
if tools/sandbox.sh "$ID" -- bash -lc 'python3 --version; python3 /work/groebner.py' > "$SCR/run.log" 2>&1; then
  cp "$SCR/run.log" "$HERE/evidence/reimplementation-run.txt"
  cat "$SCR/run.log"
else
  cp "$SCR/run.log" "$HERE/evidence/reimplementation-run.txt"
  cat "$SCR/run.log"
  exit 1
fi
