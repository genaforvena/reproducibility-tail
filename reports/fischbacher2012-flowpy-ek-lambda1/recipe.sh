#!/usr/bin/env bash
# Rebuild-and-rerun for fischbacher2012-flowpy-ek-lambda1 (E_k at lambda Lambda = 1).
# Self-contained: when the scratch directory is empty (as tools/replay.py leaves it), the
# environment is built first by impl/prepare.sh under tools/sandbox.sh --fetch (micromamba,
# Python 2.7 + scipy 0.17.1, SimpleParse, the shipped FlowPy package from arXiv 1202.5984).
# Then the driver runs inside the sandbox without network; it prints "VALUE FlowPy E_k at lambda Lambda = 1 <number>".
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
ID=fischbacher2012-flowpy-ek-lambda1
W=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$W"
if [ ! -x "$W/py2b/bin/python" ] || [ ! -d "$W/run/anc" ]; then
  cp reports/$ID/impl/prepare.sh "$W/prepare.sh"
  tools/sandbox.sh --fetch "$ID" -- bash /work/prepare.sh
fi
mkdir -p "$W/run"
cp reports/$ID/impl/run_ek.py "$W/run/run_ek.py"
# FlowPy exits 0 when its compiled module cannot be imported, so check for the VALUE line here:
# no value is a run that could not be run (exit 3), not a number.
out=$(tools/sandbox.sh "$ID" -- bash -c 'cd /work/run && LD_LIBRARY_PATH=/work/py2b/lib PYTHONPATH=/work/run/anc:/work/run /work/py2b/bin/python run_ek.py 1.0' 2>&1) || { echo "$out"; exit 3; }
echo "$out"
grep -q '^VALUE FlowPy E_k at lambda Lambda = 1 ' <<<"$out" || { echo 'recipe: no VALUE line' >&2; exit 3; }
