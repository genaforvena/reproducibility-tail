#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
python_code=$(cat reports/park2012-quantile-em-gupta-censored-normal/impl/qem.py)
tools/sandbox.sh park2012-quantile-em-gupta-censored-normal -- python3 -c "$python_code"
