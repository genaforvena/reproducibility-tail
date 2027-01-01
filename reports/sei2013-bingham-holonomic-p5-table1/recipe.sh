#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
python_code=$(cat reports/sei2013-bingham-holonomic-p5-table1/impl/bingham_series.py)
tools/sandbox.sh sei2013-bingham-holonomic-p5-table1 -- python3 -I -c "$python_code"
