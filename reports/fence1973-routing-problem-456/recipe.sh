#!/usr/bin/env bash
# Rebuild the unchanged TOMS 456 driver and rerun its fixed routing cases in the sandbox.
set -euo pipefail
ID=fence1973-routing-problem-456
URL=https://netlib.org/toms/456.gz
SHA=81a721f6df0e4e61c53fcdf39d85fb68376a2432021fca4e1dd7bd365ccaf35c
REF_SHA=39f3a62a0e8cd4d83fc1a6a6d5face17ca4d46926b1e5c993e19c330a10723e4
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
E="$here/evidence"
mkdir -p "$E"
exec > >(tee "$E/recipe-run.log") 2>&1
cd "$root"
rm -rf "$SCR"

# Fetch the registered archive and install a pinned compiler inside the fetch sandbox.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail
cd /work
curl -fsSL --retry 2 -o 456.gz '$URL'
echo '$SHA  456.gz' | sha256sum -c -
curl -fsSL --retry 2 -o micromamba.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest
tar -xjf micromamba.tar.bz2 -C /work bin/micromamba
/work/bin/micromamba --version > micromamba-version.txt
/work/bin/micromamba create -y -q -p /work/env -c conda-forge 'gfortran=16.2.0'
/work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran --version | head -n 1 > toolchain-version.txt
/work/bin/micromamba list -p /work/env --json > conda-list.json
"

# Unpack the authors' shell archive in the sandbox; its leading C comment lines precede the shell script.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; mkdir -p /work/tree; gzip -dc /work/456.gz | awk '\''seen || /^#! \/bin\/sh/ { seen=1; print }'\'' > /work/extract.sh; cd /work/tree; /bin/sh /work/extract.sh; sha256sum Fortran/Sp/Drivers/res'
sha256sum "$SCR/456.gz" | tee "$E/archive-sha256.txt"
sha256sum "$SCR/tree/Fortran/Sp/Drivers/res" | tee "$E/reference-sha256.txt"
test "$(sha256sum "$SCR/tree/Fortran/Sp/Drivers/res" | awk '{print $1}')" = "$REF_SHA"
cp "$SCR/456.gz" "$E/456.gz"
cp "$SCR/tree/Fortran/Sp/Drivers/res" "$E/reference-res"
cp "$SCR/micromamba-version.txt" "$E/micromamba-version.txt"
cp "$SCR/toolchain-version.txt" "$E/toolchain-version.txt"
cp "$SCR/conda-list.json" "$E/conda-list.json"

# These are the authors' source and build files immediately after unpacking, before any patch.
python3 -I tools/verify_sources.py manifest "$SCR/tree/Fortran/Sp" > "$SCR/manifest.pre"
# No source patch was needed; the build command below supplies the misplaced source path directly.
python3 -I tools/verify_sources.py manifest "$SCR/tree/Fortran/Sp" > "$SCR/manifest.mid"

# Source-preserving build workaround for the Makefile's missing f77 alias and src.f path.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; cd /work/tree/Fortran/Sp/Drivers; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -std=legacy -O2 -o driver driver.f ../Src/src.f'

# No author source was changed during the build.
python3 -I tools/verify_sources.py manifest "$SCR/tree/Fortran/Sp" > "$SCR/manifest.post"
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; cd /work/tree/Fortran/Sp/Drivers; ./driver > /work/pass1.txt; ./driver > /work/pass2.txt; diff -u res /work/pass1.txt; diff -u res /work/pass2.txt'
cp "$SCR/pass1.txt" "$E/pass1-output.txt"
cp "$SCR/pass2.txt" "$E/pass2-output.txt"
cp "$SCR/manifest.pre" "$E/manifest.pre"
cp "$SCR/manifest.mid" "$E/manifest.mid"
cp "$SCR/manifest.post" "$E/manifest.post"
printf 'VALUE Route length, start=1 end=1 %s\n' "$(awk '/The length of the optimal connection is/ { n++; if (n == 1) { print $NF; exit } }' "$E/pass1-output.txt")"
