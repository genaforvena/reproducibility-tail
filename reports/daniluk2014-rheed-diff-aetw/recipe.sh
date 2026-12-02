#!/usr/bin/env bash
set -euo pipefail
ID=daniluk2014-rheed-diff-aetw
URL=https://data.mendeley.com/public-files/datasets/hh4ym65vtv/files/98333e00-5714-4ab4-91fa-76c5a39a21ce/file_downloaded
SHA=b1f459d5152aad4a6977a06dd8d1518ec0763ee5dfc4ef345dc322dabe8ba3f2
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$here/evidence"
cd "$root"

# Fetch the CPC archive in the network-enabled sandbox and verify the preregistered bytes.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail; mkdir -p /work/tree; curl -fsSL --retry 2 -o /work/aetw_v1_0.tar.gz '$URL'; echo '$SHA  /work/aetw_v1_0.tar.gz' | sha256sum -c -; tar -xzf /work/aetw_v1_0.tar.gz -C /work/tree"

# The CPC source documents these exact compiler and run commands. Two clean executions must agree.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail
cd /work/tree/final_RHEED_DIFF/PROGRAM
g++ --version | head -1
g++ RHEED_DIFF.cpp -o RHEED_DIFF 2>/work/build.log
printf "\\n" | ./RHEED_DIFF > /work/run1.log
cp 1.dat /work/curve1.dat
printf "\\n" | ./RHEED_DIFF > /work/run2.log
python3 - <<"PY"
import math
from pathlib import Path
ref = [list(map(float, x.split())) for x in open("Test_Data_Fig_7/1.dat")]
a = [list(map(float, x.split())) for x in open("/work/curve1.dat")]
b = [list(map(float, x.split())) for x in open("1.dat")]
assert len(ref) == len(a) == len(b) == 500
assert all(x[0] == y[0] == z[0] for x, y, z in zip(ref, a, b))
assert all(x[1] == y[1] for x, y in zip(a, b))
maximum = max(abs(x[1] - y[1]) for x, y in zip(ref, a))
assert maximum <= 1e-6
print("rows=500 max_abs_difference=%.12g" % maximum)
print("VALUE Figure 7 intensity at glancing angle 0.5 (curve 1) %.12g" % a[0][1])
PY'
