#!/usr/bin/env bash
# Rebuild Brent's Netlib MP TEST driver in the paper sandbox.
set -euo pipefail
ID=brent1978-mp-sqrt2
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/../.." && pwd)"
cd "$repo"
E="$here/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E"
rm -rf "$SCR"
mkdir -p "$SCR"
cp "$here/impl/mpupw-charlen.patch" "$SCR/"
cp "$here/impl/istkpr.f" "$SCR/"

echo '== fetch authors sources and pinned compiler in sandbox'
tools/sandbox.sh --fetch "$ID" -- sh -c 'set -eu; cd /work; \
  curl -fsSL -o mp.f https://www.netlib.org/bmp/mp.f; \
  curl -fsSL -o test1.f https://www.netlib.org/bmp/test1.f; \
  printf "%s  %s\n" c03a74dcc47c7bee086dc5b359bb28111c3f882969e0cba5552c014b53477232 mp.f 8454bd69ccb2b20f0ca42eb2a64822acb4ce7eaf5e7e6b5650b2a17a2b99e6ef test1.f > sources.sha256; \
  sha256sum -c sources.sha256; \
  if gfortran -ffixed-line-length-none -std=legacy -O0 mp.f test1.f -o mp-original > original-attempt.log 2>&1; then rc=0; else rc=$?; fi; \
  printf "%s\n" "$rc" > original-attempt.exit; \
  curl -fsSL -o guide https://www.netlib.org/bmp/guide; \
  sha256sum guide > guide.sha256; \
  curl -fsSL -o mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; \
  mkdir -p bin; tar -xjf mm.tar.bz2 -C bin --strip-components=1 bin/micromamba; \
  test "$(./bin/micromamba --version)" = 2.10.0; \
  ./bin/micromamba --version > micromamba.txt; \
  MAMBA_ROOT_PREFIX=/work/mamba ./bin/micromamba create -y -q -p /work/fortran -c conda-forge gfortran_linux-64=16.2.0; \
  ./bin/micromamba list -p /work/fortran > environment.txt; \
  /work/fortran/bin/x86_64-conda-linux-gnu-gfortran --version > compiler.txt'

cp "$SCR/sources.sha256" "$E/sources.sha256"
cp "$SCR/original-attempt.log" "$E/original-attempt.log"
cp "$SCR/original-attempt.exit" "$E/original-attempt.exit"
cp "$SCR/guide" "$E/mp-user-guide.txt"
cp "$SCR/guide.sha256" "$E/guide.sha256"
cp "$SCR/environment.txt" "$E/environment.txt"
cp "$SCR/compiler.txt" "$E/compiler.txt"
cp "$SCR/micromamba.txt" "$E/micromamba.txt"
cp "$SCR/mp.f" "$E/mp.f"
cp "$SCR/test1.f" "$E/test1.f"

if tools/sandbox.sh "$ID" -- sh -c 'set -eu; cd /work; LD_LIBRARY_PATH=/work/fortran/lib /work/fortran/bin/x86_64-conda-linux-gnu-gfortran -ffixed-line-length-none -std=legacy -fallow-argument-mismatch -O0 mp.f test1.f -o mp-original' > "$E/original-pinned-attempt.log" 2>&1; then
  printf '0\n' > "$E/original-pinned-attempt.exit"
else
  rc=$?
  printf '%s\n' "$rc" > "$E/original-pinned-attempt.exit"
fi

echo '== apply documented machine-dependent character unpacking compatibility and build/run twice'
tools/sandbox.sh "$ID" -- sh -c 'set -eu; cd /work; \
  patch -p0 < mpupw-charlen.patch; \
  for pass in 1 2; do \
    rm -f mp-test; \
    LD_LIBRARY_PATH=/work/fortran/lib /work/fortran/bin/x86_64-conda-linux-gnu-gfortran -ffixed-line-length-none -std=legacy -fallow-argument-mismatch -O0 mp.f test1.f istkpr.f -o mp-test > build-pass${pass}.log 2>&1; \
    GFORTRAN_UNBUFFERED_ALL=1 timeout 300 ./mp-test > run-pass${pass}.txt 2>&1; \
  done; \
  value1=$(awk "/^[[:space:]]*1[.]4142135623/ {gsub(/[[:space:]]/, \"\", \$0); print; exit}" run-pass1.txt); \
  value2=$(awk "/^[[:space:]]*1[.]4142135623/ {gsub(/[[:space:]]/, \"\", \$0); print; exit}" run-pass2.txt); \
  test -n "$value1"; test "$value1" = "$value2"'

for pass in 1 2; do
  cp "$SCR/build-pass$pass.log" "$E/build-pass$pass.log"
  cp "$SCR/run-pass$pass.txt" "$E/run-pass$pass.txt"
done
value="$(awk '/^[[:space:]]*1[.]4142135623/ {gsub(/[[:space:]]/, "", $0); print; exit}' "$E/run-pass2.txt")"
echo "VALUE sqrt(2) to 40 decimal places $value"
