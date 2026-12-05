#!/usr/bin/env bash
set -euo pipefail
ID=filippone-engler2015-ulisse-concrete-ess
# The author archive and pinned environment are already provisioned by the fetch/build steps.
# This reproduces the original CPU-script attempt; it halts at the absent, undocumented cleaned data.
tools/sandbox.sh "$ID" -- sh -c 'cd /work/src/code_ulisse15/test_sgr && PATH=/work/r/bin:$PATH Rscript --vanilla real_data_small.r'
