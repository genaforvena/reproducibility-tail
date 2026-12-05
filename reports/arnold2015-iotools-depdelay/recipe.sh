#!/usr/bin/env bash
# Recheck the paper's registered-code scope discrepancy; no coefficient is emitted while the claim is blocked.
set -euo pipefail
ID=arnold2015-iotools-depdelay
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../../.." && pwd)"
cd "$root"
tools/sandbox.sh --fetch "$ID" -- bash -lc 'set -euo pipefail; curl -fLsS https://arxiv.org/pdf/1510.00041 -o /work/paper.pdf; pdftotext -layout /work/paper.pdf /work/paper.txt; grep -F "data_files = paste0(1988:2008, \".csv\")" /work/paper.txt; grep -F "DepDelay                        0.9329374752" /work/paper.txt'
