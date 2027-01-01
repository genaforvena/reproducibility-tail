#!/usr/bin/env bash
# Rebuilds and reruns christopoulos2013-legendre-trapezoid-k1 (reimplementation; no authors' code exists).
# Runs the three impl scripts inside the sandbox: the eq. (22) estimator on the as-printed test function
# (prints VALUE lines), the reading sensitivity for eq. (23), and the analytic self-check of the estimator.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
d=reports/christopoulos2013-legendre-trapezoid-k1
tools/sandbox.sh christopoulos2013-legendre-trapezoid-k1 -- python3 -I -c "$(cat $d/impl/trapezoid.py)" | tee $d/evidence/trapezoid-run1.txt
tools/sandbox.sh christopoulos2013-legendre-trapezoid-k1 -- python3 -I -c "$(cat $d/impl/readings.py)" | tee $d/evidence/readings-sandbox.txt
tools/sandbox.sh christopoulos2013-legendre-trapezoid-k1 -- python3 -I -c "$(cat $d/impl/selfcheck.py)" | tee $d/evidence/selfcheck-sandbox.txt
tools/sandbox.sh christopoulos2013-legendre-trapezoid-k1 -- python3 -I -c "$(cat $d/impl/sumsq.py)" | tee $d/evidence/sumsq-reading.txt
