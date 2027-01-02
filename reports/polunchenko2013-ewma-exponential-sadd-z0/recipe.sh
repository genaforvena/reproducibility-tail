#!/usr/bin/env bash
# Rebuild and rerun the registered EWMA SADD claim (no authors' code; reimplemented from the paper text).
set -euo pipefail
ID=polunchenko2013-ewma-exponential-sadd-z0
cd "$(git rev-parse --show-toplevel)"
E="reports/$ID/evidence"
mkdir -p "$E"
# Integral-equation solver (eqs. 3.1-3.2, ARL series 3.7-3.8) and the lambda optimisation at ARL = 100.
solver=$(cat "reports/$ID/impl/sadd_ewma.py")
tools/sandbox.sh "$ID" -- python3 -I -c "$solver" | tee "$E/run-solver.txt"
# Independent Monte Carlo cross-check of the same model at the optimum design (two seeds).
mc=$(cat "reports/$ID/impl/mc_check.py")
tools/sandbox.sh "$ID" -- python3 -I -c "$mc" | tee "$E/run-mc.txt"
