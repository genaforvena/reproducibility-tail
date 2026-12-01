#!/usr/bin/env bash
# Rebuild and rerun Moler et al., TOMS Algorithm 423 (Fortran), from its registered Netlib shell archive.
set -euo pipefail
ID=moler1972-linear-solver-423
URL=https://netlib.org/toms/423.gz
SHA=5c020b84d8b6b5c18e98793674ad2d4308bdee1a6d53bc5d5b58898046341560
MM_SHA=9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
W="/mnt/mishe-scratch/reproducibility-tail/$ID"
mkdir -p "$E/reference"

# Fetch only the registered archive, then extract the authors' shell archive in /work.
tools/sandbox.sh --fetch "$ID" -- bash -c "set -eu; rm -rf /work/pre /work/build /work/bin /work/fortran /work/fortran2 /work/fortran3 /work/mamba /work/.mamba; mkdir -p /work/pre /work/bin; curl -fsSL -o /work/423.gz '$URL'; echo '$SHA  /work/423.gz' | sha256sum -c -; gzip -dc /work/423.gz > /work/423.shar; cd /work/pre; sh /work/423.shar; sha256sum Fortran/Sp/Drivers/res" > "$E/archive-fetch.log" 2>&1 || { echo 'ARCHIVE-FETCH-FAILED' >&2; exit 1; }
tools/sandbox.sh "$ID" -- bash -c 'set -eu; cd /work/pre/Fortran/Sp/Drivers; make Res' > "$E/original-attempt.log" 2>&1 || true
tools/sandbox.sh "$ID" -- cat /work/pre/Fortran/Sp/Drivers/res > "$E/reference/res"

# G2 manifest 1/3: immediately after extraction and before any patch.
python3 -I tools/verify_sources.py manifest "$W/pre/Fortran/Sp" > "$W/manifest.pre"

# Install the pinned toolchain in scratch during a network-enabled fetch step, as required by G1.
tools/sandbox.sh --fetch "$ID" -- bash -c "set -eu; curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/2.10.0; echo '$MM_SHA  /work/mm.tar.bz2' | sha256sum -c -; tar -xjf /work/mm.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; test \"\$(/work/bin/micromamba --version)\" = 2.10.0; MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/fortran -c conda-forge gfortran_linux-64=16.2.0; ln -s /work/fortran/bin/x86_64-conda-linux-gnu-gfortran /work/bin/f77; /work/fortran/bin/x86_64-conda-linux-gnu-gfortran --version; /work/bin/micromamba list -p /work/fortran --explicit" > "$E/environment-pins.txt" 2>&1 || { echo 'TOOLCHAIN-FETCH-FAILED' >&2; exit 1; }

# The authors' Makefile fails even with gfortran: it names src.f in Drivers, but ships it in ../Src.
tools/sandbox.sh "$ID" -- bash -c 'set -eu; export PATH=/work/bin:$PATH; cd /work/pre/Fortran/Sp/Drivers; make Res' > "$E/original-source-location-failure.log" 2>&1 || true

# Extraction patch: copy all 92 lines of the authors' Src/src.f into the path the Makefile expects.
# Build tree copy is separate; the archive tree stays untouched.
tools/sandbox.sh "$ID" -- bash -c 'set -eu; cp -a /work/pre/Fortran/Sp /work/build; sed -n "1,92p" /work/build/Src/src.f > /work/build/Drivers/src.f'

# G2 manifest 2/3: after extraction patch and immediately before the authors' documented build command.
python3 -I tools/verify_sources.py manifest "$W/build" > "$W/manifest.mid"
tools/sandbox.sh "$ID" -- bash -c 'set -eu; export PATH=/work/bin:$PATH; cd /work/build/Drivers; make Res' > "$E/build.log"

# G2 manifest 3/3: after the authors' build.
python3 -I tools/verify_sources.py manifest "$W/build" > "$W/manifest.post"
python3 -I tools/verify_sources.py record --repo "$root" --id "$ID" --pre "$W/manifest.pre" --mid "$W/manifest.mid" --post "$W/manifest.post" --command 'make Res' --archive-file "$W/pre/Fortran/Sp/Src/src.f" --range 1:92 --extracted Drivers/src.f

# Clean second run of the same authors' binary and exact comparison with their shipped output.
tools/sandbox.sh "$ID" -- bash -c 'set -eu; export PATH=/work/bin:$PATH; cd /work/build/Drivers; cp Res /work/run1.out; ./driver1 > /work/run2.out; cmp /work/run1.out /work/run2.out; cmp Res res; sha256sum Res res; cat /work/run1.out' > "$E/replay.log"
value="$(awk '/SOLVE returns the solution/{n=1; next} n && $1 ~ /^2/ {print $1; exit}' "$E/replay.log")"
test -n "$value"
echo "VALUE Driver solution component 2 $value"
