#!/usr/bin/env bash
# Rebuilds and reruns wang2015-interaction-rcor-ml-h-pylori (reimplementation; no authors' code exists).
# One script (impl/fit.py): ML fit of model (25) to the 30 non-blank Table 1 cells, Newton from zero
# (pass 1, prints VALUE RCOR) and Newton from the paper's Table 2 vector (pass 2, same fit).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
d=reports/wang2015-interaction-rcor-ml-h-pylori
tools/sandbox.sh wang2015-interaction-rcor-ml-h-pylori -- python3 -c "$(cat $d/impl/fit.py)" | tee $d/evidence/fit-run1.txt
