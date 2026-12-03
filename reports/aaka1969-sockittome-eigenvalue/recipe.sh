#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
python_code=$(cat reports/aaka1969-sockittome-eigenvalue/impl/eigenvalue.py)
tools/sandbox.sh aaka1969-sockittome-eigenvalue -- python3 -c "$python_code"
