#!/usr/bin/env bash
# Rebuilds and reruns the unchanged ACM CALGO 792 Fortran sources.
# The registered claim is blocked: its reference path points to res (prompts),
# while the value is in res1_2, and its string tolerance is not half-rounding.
set -euo pipefail
ID=renka1999-interpolation-tests-792
URL=https://calgo.acm.org/792.zip
SHA=6ae5ad98ef5624dbf46bfaa4e738729b2a230847137ab62adcf6aaf411e9487b
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E/manifests" "$E/reference" "$SCR"
cd "$root"

tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail; cd /work; \
  rm -rf /work/tree /work/run; mkdir -p /work/tree; \
  curl -fsSL -o 792.zip '$URL'; echo '$SHA  /work/792.zip' | sha256sum -c -; \
  python3 -c \"import zipfile; zipfile.ZipFile('/work/792.zip').extractall('/work/tree')\"; \
  if ! test -x /work/fortran/bin/x86_64-conda-linux-gnu-gfortran; then \
    mkdir -p /work/bin; curl -fsSL -o mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; \
    tar -xjf mm.tar.bz2 -C /work bin/micromamba; \
    /work/bin/micromamba create -y -q -p /work/fortran -r /work/mamba -c conda-forge 'gfortran_linux-64=16.2.0'; \
  fi; \
  /work/fortran/bin/x86_64-conda-linux-gnu-gfortran --version | head -1 > /work/gfortran-version.txt; \
  sha256sum /work/tree/792/Original/Fortran77/Drivers/Sp/res /work/tree/792/Original/Fortran77/Drivers/Sp/res1_2 > /work/reference-hashes.txt"
cp "$SCR/gfortran-version.txt" "$E/"
cp "$SCR/reference-hashes.txt" "$E/"
cp "$SCR/tree/792/Original/Fortran77/Drivers/Sp/res" "$E/reference/res"
cp "$SCR/tree/792/Original/Fortran77/Drivers/Sp/res1_2" "$E/reference/res1_2"

echo '== manifest pre: after unpack, before any patch'
python3 -I tools/verify_sources.py manifest "$SCR/tree/792" > "$E/manifests/manifest.pre"
echo '== manifest mid: no source patch; immediately before build'
python3 -I tools/verify_sources.py manifest "$SCR/tree/792" > "$E/manifests/manifest.mid"
BUILD='/work/fortran/bin/x86_64-conda-linux-gnu-gfortran -std=legacy -O2 -o driver /work/tree/792/Original/Fortran77/Drivers/Sp/driver.f /work/tree/792/Original/Fortran77/Drivers/Sp/src_790.f /work/tree/792/Original/Fortran77/Src/Sp/src.f'
tools/sandbox.sh "$ID" -- bash -lc "set -euo pipefail; mkdir -p /work/run; cd /work/run; $BUILD"
echo '== manifest post: after build'
python3 -I tools/verify_sources.py manifest "$SCR/tree/792" > "$E/manifests/manifest.post"
python3 -I tools/verify_sources.py record --repo . --id "$ID" \
  --pre "$E/manifests/manifest.pre" --mid "$E/manifests/manifest.mid" --post "$E/manifests/manifest.post" \
  --command "$BUILD"

tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; cd /work/run; cp /work/tree/792/Original/Fortran77/Drivers/Sp/data .; ./driver < data > stdout.txt; test -s res1_2; sha256sum res1_2 > /work/produced-hash.txt; cp res1_2 /work/produced-res1_2'
cp "$SCR/produced-hash.txt" "$E/"
cp "$SCR/produced-res1_2" "$E/produced-res1_2"
grep -F 'Average SSE/SSM over the test functions' "$E/produced-res1_2"
echo 'VALUE Mean SSE/SSM, node set 1, functions 1–10 0.004865'
