#!/usr/bin/env bash
# Rebuild and run the authors' Example0d extended Kalman filter from TOMS CALGO 900.
set -euo pipefail
ID=torres2010-kalman-900
URL=https://www.netlib.org/toms/900.zip
SHA=23ce886156d61a8df6c391d769fdea70c12f18c6e498fd99b7f0776fd88d4a24
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
cd "$root"
mkdir -p "$E/manifests"

# Fetch the public registered archive and install pinned compiler/MPI/linear algebra in scratch.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail; cd /work; curl -fL --retry 2 -o 900.zip '$URL'; echo '$SHA  900.zip' | sha256sum -c - > archive-check.txt 2>&1; python3 -c 'import zipfile; zipfile.ZipFile(\"900.zip\").extractall(\"source\")'; curl -fLs --retry 2 https://micro.mamba.pm/api/micromamba/linux-64/latest -o micromamba.tar.bz2; tar -xjf micromamba.tar.bz2 -C /work bin/micromamba; /work/bin/micromamba --version > micromamba-version.txt; /work/bin/micromamba create -y -q -p /work/env -c conda-forge 'gfortran_linux-64=16.2.0' 'make=4.4.1' openmpi scalapack blas lapack > compiler-install.txt 2>&1; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran --version | head -n 1 > toolchain-version.txt"
cp "$SCR/archive-check.txt" "$E/archive-check.txt"
cp "$SCR/micromamba-version.txt" "$E/"
cp "$SCR/compiler-install.txt" "$E/"
cp "$SCR/toolchain-version.txt" "$E/"
cp "$SCR/source/900/Fortran90/Drivers/Example0d/Results/ekf.txt" "$E/shipped-ekf.txt"

# Pre-build source manifest, immediately after extraction and before any build workaround.
python3 -I tools/verify_sources.py manifest "$SCR/source/900" > "$E/manifests/manifest.pre"
# Original Makefile attempt with the installed toolchain, before any build overrides.
set +e
tools/sandbox.sh "$ID" -- bash -lc 'cd /work/source/900/Fortran90/Drivers/Example0d; /work/bin/micromamba run -p /work/env make' > "$E/original-attempt.txt" 2>&1
ORIGINAL_STATUS=$?
set -e
echo "exit=$ORIGINAL_STATUS" >> "$E/original-attempt.txt"
# Build-only workaround: point SRC at the bundled Src tree and use the installed MPI/math libraries.
python3 -I tools/verify_sources.py manifest "$SCR/source/900" > "$E/manifests/manifest.mid"
BUILD='make compile SRC=/work/source/900/Fortran90/Src FC=mpifort FLAGS="-I/work/env/include -L/work/env/lib -Wl,-rpath,/work/env/lib -fallow-argument-mismatch" BLAS=/work/env/lib/libblas.so LAPACK=/work/env/lib/liblapack.so SCALAPACK=/work/env/lib/libscalapack.so BLACSF77= BLACSMPI='
echo "BUILD COMMAND: $BUILD"
tools/sandbox.sh "$ID" -- bash -lc "set -euo pipefail; cd /work/source/900/Fortran90/Drivers/Example0d; /work/bin/micromamba run -p /work/env bash -lc '$BUILD' > /work/build.log 2>&1"
python3 -I tools/verify_sources.py manifest "$SCR/source/900" > "$E/manifests/manifest.post"
cp "$SCR/build.log" "$E/build.log"
python3 -I tools/verify_sources.py record --repo . --id "$ID" --pre "$E/manifests/manifest.pre" --mid "$E/manifests/manifest.mid" --post "$E/manifests/manifest.post" --command "$BUILD"
# Run the authors' single-process example and preserve the generated EKF output.
tools/sandbox.sh "$ID" -- bash -lc 'cd /work/source/900/Fortran90/Drivers/Example0d; /work/bin/micromamba run -p /work/env mpirun -np 1 ./example0d.exe > /work/run.log 2>&1; cp Results/ekf.txt /work/computed-ekf.txt'
cp "$SCR/run.log" "$E/run.log"
cp "$SCR/computed-ekf.txt" "$E/computed-ekf.txt"
VALUE=$(awk '$1 == "4.40000000000000" {print $2; exit}' "$E/computed-ekf.txt")
test -n "$VALUE"
echo "VALUE Example0d EKF state at t=4.4 $VALUE"
