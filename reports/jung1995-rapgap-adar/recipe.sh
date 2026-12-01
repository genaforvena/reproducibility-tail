#!/usr/bin/env bash
set -euo pipefail
id=jung1995-rapgap-adar
scratch=/mnt/mishe-scratch/reproducibility-tail/$id
rm -rf "$scratch"
mkdir -p "$scratch"
cp reports/$id/evidence/adar_v1_0.gz "$scratch/adar_v1_0.gz"
tools/sandbox.sh --fetch "$id" -- bash -lc '
  set -e
  mkdir -p /work/bin
  curl -fL --retry 1 https://micro.mamba.pm/api/micromamba/linux-64/latest | tar -xj -C /work/bin --strip-components=1 bin/micromamba
  /work/bin/micromamba create -y -p /work/env -c conda-forge "gfortran_linux-64=16.2.0=hf502a2e_4"
  gzip -dc /work/adar_v1_0.gz > /work/adar
  /work/bin/micromamba list -p /work/env --explicit > /work/environment-explicit.txt
  set +e
  /work/env/bin/x86_64-conda-linux-gnu-gfortran -ffixed-line-length-72 /work/adar -o /work/rapgap
  original_status=$?
  set -e
  printf "original compile exit: %s\\n" "$original_status"
  sed -n "5,21912p" /work/adar > /work/adar.f
  /work/env/bin/x86_64-conda-linux-gnu-gfortran -std=legacy -ffixed-line-length-72 -fdefault-real-8 /work/adar.f -o /work/rapgap
'
