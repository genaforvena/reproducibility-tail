#!/usr/bin/env bash
# Rebuild and rerun TOMS 847's spdemo sparse-grid estimate in sandboxed Octave.
set -euo pipefail
ID=klimke2005-spinterp-847
URL=https://www.netlib.org/toms/847.zip
SHA=406d855ee0542b6a31feb13d3768ebfa315ce0b0dbb79d03ebde03dbc3ace3ea
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$SCR"
cd "$root"

tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail
cd /work
test -s 847.zip || curl -fL --retry 2 -o 847.zip '$URL'
echo '$SHA  847.zip' | sha256sum -c -
test -d archive/847 || { mkdir -p archive; unzip -q 847.zip -d archive; }
test -x vendor/bin/micromamba || { mkdir -p vendor; curl -fL --retry 2 -o micromamba.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; tar -xjf micromamba.tar.bz2 -C vendor bin/micromamba; }
test -x octave/bin/octave || vendor/bin/micromamba create -y -q -p /work/octave -c conda-forge 'octave=10.3.0'
vendor/bin/micromamba run -p /work/octave octave --version | head -n 1
"

tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail
cat > /work/extract_value.m <<'"'"'EOF'"'"'
warning("off", "all");
addpath(genpath("/work/archive/847/Matlab/Sp"));
f = inline("1./((x*2-0.3).^4 +(y*3-0.7).^2+1)");
d = 2;
options = spset("Vectorized", "on");
z = spvals(f, d, [0 2; -1 1], options);
fprintf("VALUE estRelError (spdemo.m, shipped spexamples_v2.1.pdf) %.15g\n", z.estRelError);
EOF
/work/vendor/bin/micromamba run -p /work/octave octave --quiet /work/extract_value.m'
