#!/usr/bin/env bash
# Rebuild and run the authors' AADU FD test driver with a bounded compiler compatibility patch.
set -euo pipefail
ID=fullerton1986-aadu-fd
URL=https://data.mendeley.com/public-files/datasets/g9vtcj5f8r/files/3cff205a-0263-4e37-ab79-492d27add026/file_downloaded
SHA=acca1bd2d081d062da8a9c0550e5af1d52a62d9fd1aeacf2b58196cbd38e9ab0
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
E=$root/reports/$ID/evidence
exec > >(tee "$E/recipe-run.log") 2>&1
cd "$root"

tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail; cd /work; curl -fsSL --retry 2 -o aadu_v1_0.gz '$URL'; echo '$SHA  aadu_v1_0.gz' | sha256sum -c -; gzip -t aadu_v1_0.gz; curl -fsSL --retry 2 -o micromamba.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; mkdir -p /work/bin; tar -xjf micromamba.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/gfortran-env -c conda-forge 'gfortran_linux-64=16.2.0'"
cp "$here/impl/compat.py" "$SCR/compat.py"
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; cd /work; gzip -dc aadu_v1_0.gz > aadu.source; python3 /work/compat.py; PATH=/work/gfortran-env/bin:$PATH x86_64-conda-linux-gnu-gfortran -ffixed-form -fdec -std=legacy -ffixed-line-length-72 -fdefault-real-8 /work/aadu.compat.f -o /work/aadu.compat.exe > /work/compat-build.log 2>&1; /work/aadu.compat.exe > /work/aadu.compat.out 2>&1; cp /work/aadu.compat.out /work/compat-driver.out; python3 -c '\''import re; t=open("/work/aadu.compat.out").read(); m=re.search(r"^ xnu alpha fd  =\s+0\.5\s+0\.10000000000000E\+03\s+(\S+)",t,re.M); assert m, "registered FD row missing"; x=float(m.group(1).replace("E", "e")); print("VALUE FD(0.5, 100) test-run output " + format(x, ".14g"))'\'''
cp "$SCR/compat-build.log" "$E/compat-build.log"
cp "$SCR/compat-driver.out" "$E/compat-driver.out"
