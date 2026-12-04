#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
id=salmon-harmany-deledalle-willett2014-poisson-nlpca-saturn-psnr
url=https://josephsalmon.eu/code/demos/NLPCA_code.zip
sha=71b76e110edeba56da0e3344f7b7bdb74dbe07e1dc8ccf82213168d725c781f5
evidence="reports/$id/evidence"
mkdir -p "$evidence"
tools/sandbox.sh --fetch "$id" -- bash -lc '
  set -euo pipefail
  curl -fL --retry 3 -o /work/NLPCA_code.zip https://josephsalmon.eu/code/demos/NLPCA_code.zip
  printf "%s  %s\n" 71b76e110edeba56da0e3344f7b7bdb74dbe07e1dc8ccf82213168d725c781f5 /work/NLPCA_code.zip | sha256sum -c -
  mkdir -p /work/bin
  curl -fL --retry 3 -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest
  tar -xjf /work/mm.tar.bz2 -C /work bin/micromamba
  /work/bin/micromamba create -y -q -p /work/octave -r /work/mamba -c conda-forge octave
  mkdir -p /work/unpacked
  unzip -q /work/NLPCA_code.zip -d /work/unpacked
  /work/bin/micromamba run -p /work/octave octave --version
'
set +e
tools/sandbox.sh "$id" -- bash -lc 'timeout 300 /work/bin/micromamba run -p /work/octave octave --no-gui --quiet --eval "cd(\"/work/unpacked\"); run(\"DEMO_NLPCA.m\");"'
status=$?
set -e
printf 'sandbox_exit=%s\n' "$status"
printf 'No VALUE line was produced; the attempt remains blocked.\n'
