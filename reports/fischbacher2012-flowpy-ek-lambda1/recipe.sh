#!/usr/bin/env bash
# Rebuild-and-rerun for fischbacher2012-flowpy-ek-lambda1 (E_k at lambda Lambda = 1).
# Prerequisites in the scratch directory (created once, with network, by impl/setup_env.sh
# under tools/sandbox.sh --fetch): py2b/ (Python 2.7 env, scipy 0.17.1) and run/anc/
# (the shipped FlowPy package, extracted from the arXiv e-print). This script copies the
# driver in and runs it inside the sandbox; it prints "VALUE E_k_lambda_Lambda_1 <number>".
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
ID=fischbacher2012-flowpy-ek-lambda1
cp reports/$ID/impl/run_ek.py "/mnt/mishe-scratch/reproducibility-tail/$ID/run/run_ek.py"
tools/sandbox.sh "$ID" -- bash -c 'cd /work/run && LD_LIBRARY_PATH=/work/py2b/lib PYTHONPATH=/work/run/anc:/work/run /work/py2b/bin/python run_ek.py 1.0'
