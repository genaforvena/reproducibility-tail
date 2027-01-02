#!/usr/bin/env bash
# Rebuild-and-rerun for berland2010-sp-hardwall-k-table2 (K, bound state of the scaled
# charged hard-wall model, Table II). No code was released, so this is a reimplementation
# written from the paper's method text (impl/hardwall_scf.py, stdlib Python only, no fetch
# step needed). It runs at dx = 1/400 on L = 50, the grid the paper's Table I uses as its
# converged reference, and prints "VALUE <name> <number>" for the registered claim.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
ID=berland2010-sp-hardwall-k-table2
mkdir -p "/mnt/mishe-scratch/reproducibility-tail/$ID/run"
cp reports/$ID/impl/hardwall_scf.py "/mnt/mishe-scratch/reproducibility-tail/$ID/run/hardwall_scf.py"
tools/sandbox.sh "$ID" -- bash -c 'cd /work/run && /usr/bin/python3 -I hardwall_scf.py 400 50'
