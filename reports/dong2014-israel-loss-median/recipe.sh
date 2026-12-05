#!/usr/bin/env bash
set -euo pipefail
ID=dong2014-israel-loss-median
HERE=$(cd "$(dirname "$0")" && pwd)
tools/sandbox.sh "$ID" -- mkdir -p /work/impl
cat "$HERE/impl/median.py" | tools/sandbox.sh "$ID" -- sh -c 'cat > /work/median.py'
cat "$HERE/impl/israel_paid_amounts.csv" | tools/sandbox.sh "$ID" -- sh -c 'cat > /work/israel_paid_amounts.csv'
tools/sandbox.sh "$ID" -- python3 /work/median.py /work/israel_paid_amounts.csv
