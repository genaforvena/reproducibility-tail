#!/usr/bin/env bash
set -euo pipefail
ID=soranzo2012-erf-absolute-error
here="$(cd "$(dirname "$0")" && pwd)"
E="$here/evidence"
SCRATCH="/mnt/mishe-scratch/reproducibility-tail/$ID"
rm -rf "$SCRATCH"
mkdir -p "$SCRATCH" "$E"
LOG="${LOG:-$E/recipe-run.log}"
exec > >(tee "$LOG") 2>&1

# G1: inspect the paper's official source archive before any implementation run.
tools/sandbox.sh --fetch "$ID" -- bash -lc '
set -euo pipefail
curl -fL --retry 2 -o /work/paper-source.tar https://arxiv.org/src/1201.1320v1
sha256sum /work/paper-source.tar
printf "Official arXiv source members (checking for executable author code):\n"
tar -tf /work/paper-source.tar
' > "$E/original-attempt.log" 2>&1

cp "$here/impl/run.py" "$SCRATCH/run.py"
tools/sandbox.sh "$ID" -- bash -lc '
set -euo pipefail
python3 --version
sha256sum /work/run.py
python3 /work/run.py
'
