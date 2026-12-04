#!/usr/bin/env bash
# Check the published source/supplement route, then rerun the registered method.
set -euo pipefail
ID=li2016-ace-exact-ci-table1
here="$(cd "$(dirname "$0")" && pwd)"
E="$here/evidence"
SCRATCH="/mnt/mishe-scratch/reproducibility-tail/$ID"
mkdir -p "$SCRATCH" "$E"
LOG="${LOG:-$E/recipe-run.log}"
exec > >(tee "$LOG") 2>&1

tools/sandbox.sh --fetch "$ID" -- bash -lc '
set -euo pipefail
curl -fL --retry 2 -o /work/arxiv-source.tar https://arxiv.org/src/1509.07138v1
printf "%s  %s\n" 24236d36a68fe74e93a7ebd8ac1da728907aeb3517f566575ecd204d98c22b89 /work/arxiv-source.tar | sha256sum -c -
tar -tf /work/arxiv-source.tar
status=$(curl -sSL --max-time 30 -o /work/wiley-supp.html -w "%{http_code}" https://onlinelibrary.wiley.com/doi/suppl/10.1002/sim.6764)
printf "Wiley supplementary endpoint HTTP %s\n" "$status"
test "$status" = 200 || true
'

cp "$here/impl/interval.py" "$SCRATCH/interval.py"
cp "$here/impl/crosscheck.py" "$SCRATCH/crosscheck.py"
tools/sandbox.sh "$ID" -- bash -lc '
set -euo pipefail
python3 --version
python3 /work/interval.py
python3 /work/crosscheck.py
'
