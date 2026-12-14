#!/usr/bin/env bash
# Rebuild and run the CPC MOLED default case inside the sandbox.
set -euo pipefail
ID=houili2003-moled-adsg
URL=https://elsevier.digitalcommonsdata.com/public-api/zip/cdv7kc536r/download/1
ZIP_SHA=33ff8674e1c3987a4b1ea7bc74e1677b9a7c7293aa00e2f2ae51b969192be395
root="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$root"

tools/sandbox.sh --fetch "$ID" -- bash -s <<'FETCH'
set -euo pipefail
curl -fL --connect-timeout 20 --max-time 120 -o /work/moled.zip https://elsevier.digitalcommonsdata.com/public-api/zip/cdv7kc536r/download/1
echo '33ff8674e1c3987a4b1ea7bc74e1677b9a7c7293aa00e2f2ae51b969192be395  /work/moled.zip' | sha256sum -c -
rm -rf /work/dataset /work/authors
mkdir -p /work/dataset /work/authors
unzip -q /work/moled.zip -d /work/dataset
tar -xzf /work/dataset/*/adsg_v1_0.tar.gz -C /work/authors
test -x /work/bin/micromamba || { curl -fsSL --connect-timeout 20 --max-time 120 -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; tar -xjf /work/mm.tar.bz2 -C /work bin/micromamba; }
test -x /work/env/bin/gfortran || /work/bin/micromamba create -y -q -p /work/env -r /work/mamba -c conda-forge gfortran=16.2.0
/work/bin/micromamba --version > /work/micromamba-version.txt
/work/env/bin/gfortran --version | head -1 > /work/gfortran-version.txt
FETCH

tools/sandbox.sh "$ID" -- bash -s <<'RUN'
set -euo pipefail
export PATH=/work/env/bin:$PATH
cd /work/authors
gfortran -O4 -o moled.exe moled_modules.f90 moled.f90
timeout 180s ./moled.exe < default_nlist > /work/run.stdout 2> /work/run.stderr
cat /work/run.stdout
cat /work/run.stderr >&2
awk '$1 == "(t-t0)/tunit," && $NF == 60000 { getline; if ($1 == "j," && $2 == "d") { print "VALUE MOLED default test current j at 20 V " $4; exit } }' /work/run.stdout
RUN
