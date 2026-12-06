#!/usr/bin/env bash
set -euo pipefail

ID=thacker2010-sheppack-qshep2d-relative-error
ARCHIVE_SHA=0e92625bfe0db42b932f6fee0a7ce4a6580f643e6fca3a778c008286388914a9
SOURCE_SHA=76175d21abe897c9bf120fe9b161feb0db320e0ba42f7bcb483989758d6371e6
URL=https://netlib.org/toms/905.zip
COMPILER=/work/gfortran-env/bin/x86_64-conda-linux-gnu-gfortran

# Fetch only the registered archive and the pinned Fortran toolchain.
tools/sandbox.sh --fetch "$ID" -- sh -c "set -eu
  curl -fsSL --retry 2 -o /work/905.zip '$URL'
  echo '$ARCHIVE_SHA  /work/905.zip' | sha256sum -c -
  rm -rf /work/unpacked /work/build
  mkdir -p /work/unpacked
  unzip -q /work/905.zip -d /work/unpacked
  echo '$SOURCE_SHA  /work/unpacked/905/Fortran95/Src/qshep2d.f95' | sha256sum -c -
  mkdir -p /work/mamba
  curl -fsSL https://micro.mamba.pm/api/micromamba/linux-64/latest | tar -xj -C /work/mamba bin/micromamba
  /work/mamba/bin/micromamba create -y -p /work/gfortran-env -c conda-forge gfortran_linux-64=16.2.0
  /work/mamba/bin/micromamba run -p /work/gfortran-env '$COMPILER' --version
"

run_output=$(tools/sandbox.sh "$ID" -- sh -c "set -eu
  mkdir -p /work/build
  cp /work/unpacked/905/Doc/Makefile /work/build/Makefile
  cp /work/unpacked/905/Fortran95/Src/*.f95 /work/build/
  cp /work/unpacked/905/Fortran95/Drivers/*.f95 /work/build/
  cd /work/build
  make F77='$COMPILER' test_qshep2d
  ./test_qshep2d
")
printf '%s\n' "$run_output"
rq=$(printf '%s\n' "$run_output" | awk '$1 == "Q" { print $NF; exit }')
test -n "$rq"
printf 'VALUE QSHEP2 maximum interpolation error in machine epsilons %s\n' "$rq"
