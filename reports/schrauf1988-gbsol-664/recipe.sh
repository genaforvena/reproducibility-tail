#!/usr/bin/env bash
# Rebuild and run Schrauf's Algorithm 664 driver, extracting its source from the appended sample output.
set -euo pipefail
ID=schrauf1988-gbsol-664
URL=https://netlib.org/toms/664.gz
SHA=0c56194025ccab0cae2fb334d3ad6513f69f1b81b61088d7d28c8f86b6ee427c
MM_SHA=9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E/manifests"
rm -rf "$SCR"
mkdir -p "$SCR/pre" "$SCR/bin"

# Fetch the registered archive, keep its decompressed bytes, and install a pinned compiler in scratch.
tools/sandbox.sh --fetch "$ID" -- bash -c "set -eu; curl -fsSL --retry 2 -o /work/664.gz '$URL'; echo '$SHA  /work/664.gz' | sha256sum -c -; gzip -dc /work/664.gz > /work/pre/664.f; curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/2.10.0; echo '$MM_SHA  /work/mm.tar.bz2' | sha256sum -c -; tar -xjf /work/mm.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/fortran -c conda-forge gfortran_linux-64=16.2.0 > /work/compiler-install.txt 2>&1; /work/bin/micromamba run -p /work/fortran x86_64-conda-linux-gnu-gfortran --version > /work/toolchain-version.txt; /work/bin/micromamba list -p /work/fortran --explicit > /work/environment-explicit.txt; sed -n '1291,1536p' /work/pre/664.f > /work/third-test-reference.txt; sha256sum /work/third-test-reference.txt > /work/reference-check.txt"
cp "$SCR/compiler-install.txt" "$E/compiler-install.txt"
cp "$SCR/toolchain-version.txt" "$E/toolchain-version.txt"
cp "$SCR/environment-explicit.txt" "$E/environment-explicit.txt"
cp "$SCR/reference-check.txt" "$E/reference-check.txt"
cp "$SCR/third-test-reference.txt" "$E/third-test-reference.txt"

# G2 manifest 1/3: immediately after archive unpack and before the extraction patch.
python3 -I tools/verify_sources.py manifest "$SCR/pre" > "$E/manifests/manifest.pre"
# Original artifact attempt: the downloaded file includes appended non-Fortran sample output.
set +e
tools/sandbox.sh "$ID" -- bash -c '/work/bin/micromamba run -p /work/fortran x86_64-conda-linux-gnu-gfortran -std=legacy -o /work/unextracted /work/pre/664.f' > "$E/original-attempt.log" 2>&1
ORIGINAL_STATUS=$?
set -e
echo "exit=$ORIGINAL_STATUS" >> "$E/original-attempt.log"
test "$ORIGINAL_STATUS" -ne 0

# Extraction patch: copy the contiguous author source range before the appended sample output.
tools/sandbox.sh "$ID" -- bash -c 'set -eu; sed -n "1,1287p" /work/pre/664.f > /work/pre/driver.f'
# G2 manifest 2/3: after extraction and immediately before the build command.
python3 -I tools/verify_sources.py manifest "$SCR/pre" > "$E/manifests/manifest.mid"
BUILD='/work/bin/micromamba run -p /work/fortran x86_64-conda-linux-gnu-gfortran -std=legacy -o /work/driver /work/pre/driver.f'
tools/sandbox.sh "$ID" -- bash -lc "$BUILD" > "$E/build.log" 2>&1
# G2 manifest 3/3: after the authors' source has been compiled.
python3 -I tools/verify_sources.py manifest "$SCR/pre" > "$E/manifests/manifest.post"
python3 -I tools/verify_sources.py record --repo "$root" --id "$ID" --pre "$E/manifests/manifest.pre" --mid "$E/manifests/manifest.mid" --post "$E/manifests/manifest.post" --command "$BUILD" --archive-file "$SCR/pre/664.f" --range 1:1287 --extracted driver.f

# Run the unchanged six-test driver and retain its complete stdout.
tools/sandbox.sh "$ID" -- bash -c '/work/driver > /work/run.log'
cp "$SCR/run.log" "$E/run.log"
VALUE="$(awk '/T H I R D   T E S T/{third=1} third && /JERR[[:space:]]*=/ {gsub(/[^0-9]/,"",$0); print $0; exit}' "$E/run.log")"
test "$VALUE" = 1
echo "VALUE GBSOL JERR, test 3 $VALUE"
