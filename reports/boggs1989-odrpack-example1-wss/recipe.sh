#!/usr/bin/env bash
# Rebuild and rerun Netlib ODRPACK 2.01 TEST in the isolated sandbox.
set -euo pipefail
ID=boggs1989-odrpack-example1-wss
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/../.." && pwd)"
cd "$repo"
E="$here/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E"
rm -rf "$SCR"
echo "== fetch registered ODRPACK sources and install pinned Fortran compiler"
tools/sandbox.sh --fetch "$ID" -- sh -c 'set -eu; cd /work; mkdir -p bin; \
  curl -fsSL -o d_test.f https://netlib.org/odrpack/d_test.f; \
  curl -fsSL -o d_odr.f https://netlib.org/odrpack/d_odr.f; \
  curl -fsSL -o d_lpkbls.f https://netlib.org/odrpack/d_lpkbls.f; \
  curl -fsSL -o d_mprec0.f https://netlib.org/odrpack/d_mprec0.f; \
  curl -fsSL -o test.txt https://netlib.org/odrpack/test.txt; \
  echo 28daba09b698293e3cff2cbf82f7286acd183696cc6dffcf203335761115a5e3\ \ test.txt | sha256sum -c; \
  printf "%s  %s\n" fa11e2eafb1d1c1cab8b5be44834579220bde46c58cf23d6f256fa31b9f8a0b5 d_test.f e7be85d8b87768a3f5c9e9ea405a6534f1350c7511394950665b00959bee718b d_odr.f b3ef6c2c683cdaf4fc903a03091478a29389ae7fa217c222951c83e1fd9913bd d_lpkbls.f e5b38d35fab62b66cd0a3068111fc2a77f76ecae5090a2b14ee80a9c10984b24 d_mprec0.f > sources.sha256; sha256sum -c sources.sha256; \
  curl -fsSL -o mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; \
  tar -xjf mm.tar.bz2 -C bin --strip-components=1 bin/micromamba; test "$(./bin/micromamba --version)" = 2.10.0; \
  MAMBA_ROOT_PREFIX=/work/mamba ./bin/micromamba create -y -q -p /work/fortran -c conda-forge gfortran_linux-64=16.2.0; \
  ./bin/micromamba list -p /work/fortran > environment.txt; \
  /work/fortran/bin/x86_64-conda-linux-gnu-gfortran --version > compiler.txt'
cp "$SCR/sources.sha256" "$E/sources.sha256"
cp "$SCR/environment.txt" "$E/environment.txt"
cp "$SCR/compiler.txt" "$E/compiler.txt"
for pass in 1 2; do
  echo "== original TEST clean pass $pass"
  tools/sandbox.sh "$ID" -- sh -c 'set -eu; cd /work; rm -f REPORT SUMMARY odrpack-test; LD_LIBRARY_PATH=/work/fortran/lib /work/fortran/bin/x86_64-conda-linux-gnu-gfortran -ffixed-line-length-none -std=legacy -O2 d_test.f d_odr.f d_lpkbls.f d_mprec0.f -o odrpack-test; timeout 300 ./odrpack-test; cp REPORT report-pass' > "$E/pass$pass.log"
  cp "$SCR/report-pass" "$E/report-pass$pass.txt"
done
value="$(awk '/FINAL WEIGHTED SUMS OF SQUARES/{print $NF; exit}' "$E/report-pass2.txt")"
test -n "$value"
value="${value//D/E}"
echo "VALUE Example 1 final weighted sum of squares $value"
