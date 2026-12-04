#!/usr/bin/env bash
set -euo pipefail
ID=aoki2010-fractional-factorial-groebner-basis
here="$(cd "$(dirname "$0")" && pwd)"
E="$here/evidence"
SCRATCH="/mnt/mishe-scratch/reproducibility-tail/$ID"
mkdir -p "$SCRATCH" "$E"
LOG="${LOG:-$E/recipe-run.log}"
exec > >(tee "$LOG") 2>&1

tools/sandbox.sh --fetch "$ID" -- bash -lc '
set -euo pipefail
curl -fL --retry 2 -o /work/arxiv-source.gz https://arxiv.org/e-print/1004.1876v1
printf "%s  %s\\n" 16d0df2445ebccfd6f817c37bef24138ba9c0afb2f925c3aa5182daa2e45de1f /work/arxiv-source.gz | sha256sum -c -
gzip -l /work/arxiv-source.gz
gzip -dc /work/arxiv-source.gz | grep -F "x_7^2-1" >/dev/null
'
cp "$here/impl/groebner.py" "$SCRATCH/groebner.py"
cp "$here/impl/crosscheck.py" "$SCRATCH/crosscheck.py"
tools/sandbox.sh "$ID" -- bash -lc '
set -euo pipefail
python3 --version
python3 /work/groebner.py
python3 /work/crosscheck.py
'
