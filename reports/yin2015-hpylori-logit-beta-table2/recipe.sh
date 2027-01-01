#!/usr/bin/env bash
# Rebuilds and reruns yin2015-hpylori-logit-beta-table2 (reimplementation; no authors' code exists).
# Pass 1: Newton-Raphson ML fit of model (1) to the Table 1 counts (prints VALUE beta_ML).
# Pass 2: score at the paper's Table 2 vector, profile fit with beta fixed at -0.87, and comparison.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
d=reports/yin2015-hpylori-logit-beta-table2
tools/sandbox.sh yin2015-hpylori-logit-beta-table2 -- python3 -c "$(cat $d/impl/fit.py)" | tee $d/evidence/fit-run1.txt
code="$(sed -n '1,/^K = 8/p' $d/impl/fit.py | sed '$d')"$'\n'"$(cat $d/impl/second_pass.py)"
tools/sandbox.sh yin2015-hpylori-logit-beta-table2 -- python3 -c "$code" | tee $d/evidence/second-pass-run2.txt
