#!/usr/bin/env bash
# Rebuild and run the authors' double-precision Algorithm 881 driver.
set -euo pipefail
ID=fraysse2008-fgmres-881
URL=https://netlib.org/toms/881.zip
SHA=b001474869a2fdb7243b88d80ed13f893fc882fe3c69c1c9a26a9570445fe49d
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
cd "$root"
mkdir -p "$E"

# Fetch and hash-check the registered archive; install the pinned toolchain in scratch.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail; cd /work; curl -fL --retry 2 -o 881.zip '$URL'; echo '$SHA  881.zip' | sha256sum -c - > archive-check.txt 2>&1; python3 -c 'import zipfile; zipfile.ZipFile(\"881.zip\").extractall(\"source\")'; curl -fLs --retry 2 https://micro.mamba.pm/api/micromamba/linux-64/latest -o micromamba.tar.bz2; tar -xjf micromamba.tar.bz2 -C /work bin/micromamba; /work/bin/micromamba --version > micromamba-version.txt; /work/bin/micromamba create -y -q -p /work/env -c conda-forge 'gfortran_linux-64=16.2.0' 'make=4.4.1' 'openmpi=5.0.11' 'blas=2.312' 'lapack=3.11.0' > compiler-install.txt 2>&1; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran --version | head -n 1 > toolchain-version.txt; /work/bin/micromamba run -p /work/env mpif90 --version | head -n 1 > mpi-version.txt; /work/bin/micromamba list -p /work/env > environment-pins.txt; find source/881 -maxdepth 3 -type f | sort > archive-files.txt"

# Run the authors' unchanged makefile and the shipped deterministic driver input.
tools/sandbox.sh "$ID" -- bash -lc '/work/bin/micromamba run -p /work/env bash -lc '\''cd /work/source/881/Test/Test_dFGMRES; make clean; make'\'' > /work/build.log 2>&1'
tools/sandbox.sh "$ID" -- bash -lc '/work/bin/micromamba run -p /work/env bash -lc '\''cd /work/source/881/Test/Test_dFGMRES; ./dDriver < in.Driver.ref > /work/driver-run.log; cp sol_Testfgmres /work/computed-driver.ref; cp fort.20 /work/fort.20; cp fort.30 /work/fort.30'\'''
tools/sandbox.sh "$ID" -- bash -lc 'grep -F "Orthogonalisation" /work/computed-driver.ref | head -n 1; grep -F "Restart" /work/computed-driver.ref | head -n 1; grep -F "info(1)" /work/computed-driver.ref | head -n 1; grep -F "rinfo" /work/computed-driver.ref | head -n 1'
cp "$SCR/archive-check.txt" "$E/archive-check.txt"
cp "$SCR/compiler-install.txt" "$E/compiler-install.txt"
cp "$SCR/environment-pins.txt" "$E/environment-pins.txt"
cp "$SCR/micromamba-version.txt" "$E/micromamba-version.txt"
cp "$SCR/toolchain-version.txt" "$E/toolchain-version.txt"
cp "$SCR/mpi-version.txt" "$E/mpi-version.txt"
cp "$SCR/archive-files.txt" "$E/archive-files.txt"
cp "$SCR/build.log" "$E/build.log"
cp "$SCR/driver-run.log" "$E/driver-run.log"
cp "$SCR/source/881/Test/Test_dFGMRES/in.Driver.ref" "$E/driver-input.txt"
cp "$SCR/source/881/Test/Test_dFGMRES/sol_Testfgmres.Driver.ref" "$E/shipped-reference.txt"
cp "$SCR/computed-driver.ref" "$E/computed-driver.ref"
cp "$SCR/fort.20" "$E/fort.20"
cp "$SCR/fort.30" "$E/fort.30"
VALUE="$(sed -n 's/.*info(2) = *//p' "$E/computed-driver.ref" | head -n 1 | tr -d '[:space:]')"
test -n "$VALUE"
echo "VALUE Double-precision driver outer iterations $VALUE"
