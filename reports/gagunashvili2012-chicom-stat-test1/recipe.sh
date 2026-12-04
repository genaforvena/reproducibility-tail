#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
ID=gagunashvili2012-chicom-stat-test1
HERE="reports/$ID"
python_code=$(cat "$HERE/impl/chicom_test1.py")
tools/sandbox.sh "$ID" -- python3 -c "$python_code"
