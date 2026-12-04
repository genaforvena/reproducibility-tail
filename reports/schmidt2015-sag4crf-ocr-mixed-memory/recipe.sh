#!/usr/bin/env bash
set -euo pipefail
id=schmidt2015-sag4crf-ocr-mixed-memory
scratch=/mnt/mishe-scratch/reproducibility-tail/$id
repo=$(cd "$(dirname "$0")/../.." && pwd)
rm -rf "$scratch"
mkdir -p "$scratch"
cp "$repo/reports/$id/impl/memory_ratio.m" "$scratch/memory_ratio.m"

"$repo/tools/sandbox.sh" --fetch "$id" -- bash -c '
  set -e
  curl -fsSL -o /work/SAG4CRF.zip https://www.cs.ubc.ca/~schmidtm/Software/SAG4CRF.zip
  echo "ee7de3df47f3423cdd207485588e9bba1ce1d24f8f2ad641e57b9840a00a4303  /work/SAG4CRF.zip" | sha256sum -c -
  unzip -q /work/SAG4CRF.zip -d /work/source
  curl -fsSL -o /work/micromamba.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest
  mkdir -p /work/bin
  tar -xjf /work/micromamba.tar.bz2 -C /work bin/micromamba
  /work/bin/micromamba create -y -q -p /work/env -r /work/mamba -c conda-forge octave=10.3.0
  /work/env/bin/octave --version | head -1 > /work/environment.txt
'

"$repo/tools/sandbox.sh" "$id" -- bash -c '
  set -e
  cd /work/source/SAG4CRF/misc
  cat /work/environment.txt
  /work/env/bin/octave --no-gui --quiet /work/memory_ratio.m
'
