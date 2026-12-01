#!/usr/bin/env bash
# Rebuild and run Jonasson's shipped DISPMODULE demo in the sandbox.
set -euo pipefail
ID=jonasson2009-dispmodule-892
URL=https://netlib.org/toms/892.zip
SHA=70f26e7ed0be87e933f744034d1581af98edfe408079fd71e6a137a8fdf0d44d
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
cd "$root"
mkdir -p "$E"

# Fetch and unpack the registered bytes. The pre manifest immediately follows unpacking.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail; cd /work; curl -fL --retry 2 -o 892.zip '$URL'; echo '$SHA  892.zip' | sha256sum -c - > archive-check.txt 2>&1; unzip -oq 892.zip"
cp "$SCR/archive-check.txt" "$E/archive-check.txt"
cp "$SCR/892/Fortran90/Drivers/expected-demo-output.txt" "$E/expected-demo-output.txt"
python3 -I tools/verify_sources.py manifest "$SCR/892" > "$E/manifest.pre"

# Install a pinned compiler in scratch; the archive itself has no Makefile.
tools/sandbox.sh --fetch "$ID" -- bash -lc 'set -euo pipefail; cd /work; curl -fLs --retry 2 https://micro.mamba.pm/api/micromamba/linux-64/latest -o micromamba.tar.bz2; tar -xjf micromamba.tar.bz2 -C /work bin/micromamba; /work/bin/micromamba --version > micromamba-version.txt; rm -rf /work/env; /work/bin/micromamba create -y -p /work/env -c conda-forge "gfortran_linux-64=13.2.0" "make=4.4.1" > compiler-install.txt 2>&1; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran --version | head -n 1 > toolchain-version.txt'
cp "$SCR/micromamba-version.txt" "$E/micromamba-version.txt"
cp "$SCR/compiler-install.txt" "$E/compiler-install.txt"
cp "$SCR/toolchain-version.txt" "$E/toolchain-version.txt"

# First try the authors' documented build command with the installed compiler.
set +e
tools/sandbox.sh "$ID" -- bash -lc 'cd /work/892/Fortran90/Drivers && /work/bin/micromamba run -p /work/env make demo compiler=gfortran platform=unix' > "$E/original-attempt.log" 2>&1
ORIGINAL_STATUS=$?
set -e
printf 'exit=%s\n' "$ORIGINAL_STATUS" >> "$E/original-attempt.log"

# The authors' sources are untouched. Record the no-edit workaround as build-only.
python3 -I tools/verify_sources.py manifest "$SCR/892" > "$E/manifest.mid"
BUILD='x86_64-conda-linux-gnu-gfortran -ffree-line-length-none -O2 ../Src/dispmodule.f90 dispdemo.f90 -o dispdemo'
tools/sandbox.sh "$ID" -- bash -lc "set -euo pipefail; cd /work/892/Fortran90/Drivers; /work/bin/micromamba run -p /work/env $BUILD"
python3 -I tools/verify_sources.py manifest "$SCR/892" > "$E/manifest.post"
python3 -I tools/verify_sources.py record --repo . --id "$ID" --pre "$E/manifest.pre" --mid "$E/manifest.mid" --post "$E/manifest.post" --command "$BUILD"

# Run the compiled authors' demo and preserve its complete stdout.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; cd /work/892/Fortran90/Drivers; ./dispdemo > /work/demo-output.txt'
cp "$SCR/demo-output.txt" "$E/demo-output.txt"
VALUE=$(sed -n '3s/.* //p' "$E/demo-output.txt")
test "$VALUE" = 148.413
echo "VALUE Demo A(3,3) formatted display $VALUE"
