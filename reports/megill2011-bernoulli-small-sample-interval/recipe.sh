#!/usr/bin/env bash
# Fetch and inspect the official paper source, then rerun the registered method.
set -euo pipefail
ID=megill2011-bernoulli-small-sample-interval
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCRATCH="/mnt/mishe-scratch/reproducibility-tail/$ID"
mkdir -p "$SCRATCH" "$E"
LOG="${LOG:-$E/recipe-run.log}"
exec > >(tee "$LOG") 2>&1

# The official v1 source archive is a single gzip-compressed TeX manuscript.
tools/sandbox.sh --fetch "$ID" -- bash -lc '
set -euo pipefail
curl -fL --retry 2 -o /work/paper-source.tex.gz https://arxiv.org/src/1105.1486v1
printf "%s  %s\n" c69916c417c118ef3409638914b1841049cbfa2ebb6268635fa5d8d79b59c549 /work/paper-source.tex.gz | sha256sum -c -
gzip -dc /work/paper-source.tex.gz > /work/paper-source.tex
file /work/paper-source.tex
grep -nE "section\{The exact method\}|Example 1|regularized incomplete beta|x_1\\approx|x_2\\approx" /work/paper-source.tex
sha256sum /work/paper-source.tex.gz
'

cp "$here/impl/interval.py" "$SCRATCH/interval.py"
tools/sandbox.sh "$ID" -- bash -lc '
set -euo pipefail
python3 --version
python3 /work/interval.py
'
