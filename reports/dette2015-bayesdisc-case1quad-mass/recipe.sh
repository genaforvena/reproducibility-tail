#!/usr/bin/env bash
set -euo pipefail
id=dette2015-bayesdisc-case1quad-mass
scratch="/mnt/mishe-scratch/reproducibility-tail/$id"
rm -rf "$scratch"
mkdir -p "$scratch"
cp "reports/$id/impl/reproduce.py" "$scratch/reproduce.py"
tools/sandbox.sh --fetch "$id" -- python3 -m pip install --target /work/vendor numpy==2.2.6 scipy==1.15.3
tools/sandbox.sh "$id" -- env PYTHONPATH=/work/vendor python3 reproduce.py
