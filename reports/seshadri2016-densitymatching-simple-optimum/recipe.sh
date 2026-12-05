#!/usr/bin/env bash
set -euo pipefail

ID=seshadri2016-densitymatching-simple-optimum
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
scratch="/mnt/mishe-scratch/reproducibility-tail/$ID"

rm -rf "$scratch"
mkdir -p "$scratch"
cp "$here/impl/simple_response.py" "$scratch/simple_response.py"
cd "$root"
tools/sandbox.sh "$ID" -- python3 --version
tools/sandbox.sh "$ID" -- python3 /work/simple_response.py
