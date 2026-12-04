#!/usr/bin/env bash
# Fetch the published source and rerun a faithful implementation of the paper's
# Section 2 importance-sampling algorithm. Author source has no IS executable.
set -euo pipefail
ID=gertsbakh2013-exp-convolution-is
here="$(cd "$(dirname "$0")" && pwd)"
E="$here/evidence"
SCRATCH="/mnt/mishe-scratch/reproducibility-tail/$ID"
rm -rf "$SCRATCH"
mkdir -p "$SCRATCH" "$E"
LOG="${LOG:-$E/recipe-run.log}"
exec > >(tee "$LOG") 2>&1

tools/sandbox.sh --fetch "$ID" -- bash -lc '
set -euo pipefail
curl -fL --retry 2 -o /work/source.tar https://arxiv.org/src/1306.5417v2
printf "%s  %s\n" f799f813af282f7539b0010ee0b02796fea91ab1845ae2100af09ff71a75564c /work/source.tar | sha256sum -c -
printf "Published source members:\n"
tar -tf /work/source.tar
printf "IS algorithm source lines:\n"
tar -xOf /work/source.tar convolution-estimation-rev.tex | nl -ba | sed -n "390,425p;430,468p"
'

cp "$here/impl/run.py" "$SCRATCH/run.py"
tools/sandbox.sh "$ID" -- bash -lc '
set -euo pipefail
python3 --version
sha256sum /work/run.py
python3 /work/run.py
'
