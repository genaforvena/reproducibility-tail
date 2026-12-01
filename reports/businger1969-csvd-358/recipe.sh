#!/usr/bin/env bash
# Rebuild and run the authors' Algorithm 358 TEST01 singular-value driver.
set -euo pipefail
ID=businger1969-csvd-358
URL=https://netlib.org/toms/358.gz
SHA=d20207f4e47c71f4e61d8b9d3d633949cf08fbbc53a383cd21a58d9b93bacac2
REFSHA=5c717c1ec40c736f7af6a4dde7d7774a62b17af4c2304bdf556c056643de085e
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
cd "$root"
mkdir -p "$E/manifests"

# Fetch the registered Netlib archive, unpack it in scratch, and install the pinned compiler.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail; cd /work; curl -fL --retry 2 -o 358.gz '$URL'; echo '$SHA  358.gz' | sha256sum -c - > archive-check.txt 2>&1; gzip -dc 358.gz > 358.sh; sed -n '/^#! \\/bin\\/sh/,\$p' 358.sh > 358.archive.sh; sh 358.archive.sh > unpack.log 2>&1; wc -c 358.sh > archive-size.txt; sha256sum Fortran/Sp/Drivers/res > reference-hash.txt; curl -fLs --retry 2 https://micro.mamba.pm/api/micromamba/linux-64/latest -o micromamba.tar.bz2; tar -xjf micromamba.tar.bz2 -C /work bin/micromamba; /work/bin/micromamba --version > micromamba-version.txt; /work/bin/micromamba create -y -q -p /work/env -c conda-forge 'gfortran_linux-64=16.2.0' 'make=4.4.1' > compiler-install.txt 2>&1; printf 'Requested: gfortran_linux-64=16.2.0 make=4.4.1\\n' >> compiler-install.txt; /work/bin/micromamba list -p /work/env >> compiler-install.txt; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran --version | head -n 1 > toolchain-version.txt"
cp "$SCR/archive-check.txt" "$E/"
cp "$SCR/archive-size.txt" "$E/"
cp "$SCR/reference-hash.txt" "$E/"
cp "$SCR/micromamba-version.txt" "$E/"
cp "$SCR/compiler-install.txt" "$E/"
cp "$SCR/toolchain-version.txt" "$E/"
cp "$SCR/Fortran/Sp/Drivers/res" "$E/shipped-res.txt"

# Pre-build source manifest, immediately after unpack and before any build workaround.
python3 -I tools/verify_sources.py manifest "$SCR/Fortran/Sp" > "$E/manifests/manifest.pre"
# Original Makefile attempt with the installed compiler, before any build workaround.
set +e
tools/sandbox.sh "$ID" -- bash -lc 'cd /work/Fortran/Sp/Drivers; /work/bin/micromamba run -p /work/env env F77=x86_64-conda-linux-gnu-gfortran make' > "$E/original-attempt.txt" 2>&1
ORIGINAL_STATUS=$?
set -e
echo "exit=$ORIGINAL_STATUS" >> "$E/original-attempt.txt"
test "$ORIGINAL_STATUS" -ne 0

# Build-only workaround: compile the unchanged authors' source from its shipped Src directory.
python3 -I tools/verify_sources.py manifest "$SCR/Fortran/Sp" > "$E/manifests/manifest.mid"
tools/sandbox.sh "$ID" -- bash -lc "cd /work/Fortran/Sp/Drivers && /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -c ../Src/src.f -o src.o"
tools/sandbox.sh "$ID" -- bash -lc "cd /work/Fortran/Sp/Drivers && /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -c driver.f -o driver.o"
tools/sandbox.sh "$ID" -- bash -lc "cd /work/Fortran/Sp/Drivers && /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -o driver driver.o src.o"
python3 -I tools/verify_sources.py manifest "$SCR/Fortran/Sp" > "$E/manifests/manifest.post"
python3 -I tools/verify_sources.py record --repo . --id "$ID" --pre "$E/manifests/manifest.pre" --mid "$E/manifests/manifest.mid" --post "$E/manifests/manifest.post" \
  --command 'tools/sandbox.sh "$ID" -- bash -lc "cd /work/Fortran/Sp/Drivers && /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -c ../Src/src.f -o src.o"' \
  --command 'tools/sandbox.sh "$ID" -- bash -lc "cd /work/Fortran/Sp/Drivers && /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -c driver.f -o driver.o"' \
  --command 'tools/sandbox.sh "$ID" -- bash -lc "cd /work/Fortran/Sp/Drivers && /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -o driver driver.o src.o"'

# Run the two authors' test routines; compare the registered TEST01 scalar with res.
tools/sandbox.sh "$ID" -- bash -lc 'cd /work/Fortran/Sp/Drivers && ./driver > /work/run-output.txt'
cp "$SCR/run-output.txt" "$E/run-output.txt"
VALUE=$(awk '/Singular values:/{getline; getline; print $1; exit}' "$E/run-output.txt")
REFERENCE=$(awk '/Singular values:/{getline; getline; print $1; exit}' "$E/shipped-res.txt")
test "$VALUE" = "$REFERENCE"
test "$VALUE" = 2.43285
echo "VALUE TEST01 largest singular value $VALUE"
