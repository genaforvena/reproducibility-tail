#!/usr/bin/env bash
# Rebuild the unchanged TOMS 365 driver and run its two examples in the sandbox.
set -euo pipefail
ID=bach1969-crf-365
URL=https://netlib.org/toms/365.gz
SHA=ddee5e89d632444d0068c977110c20343e08180a8f378639da3d24ca182e93f6
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
cd "$root"
rm -rf "$SCR"

# Fetch only the registered archive and the compiler toolchain inside the sandbox.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail
cd /work
curl -fL --retry 2 -o 365.gz '$URL'
echo '$SHA  365.gz' | sha256sum -c -
gunzip -c 365.gz > 365.shar
curl -fLs --retry 2 https://micro.mamba.pm/api/micromamba/linux-64/latest -o micromamba.tar.bz2
tar -xjf micromamba.tar.bz2 -C /work bin/micromamba
/work/bin/micromamba --version > micromamba-version.txt
/work/bin/micromamba create -y -q -p /work/env -c conda-forge 'gfortran_linux-64=16.2.0'
/work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran --version | head -n 1 > toolchain-version.txt
"

# Run only the archive's extraction script, in the untrusted-code sandbox.
tools/sandbox.sh "$ID" -- python3 -c 'p="/work/365.shar"; s=open(p).read(); open("/work/extract.sh","w").write(s[s.index("#! /bin/sh"):])'
tools/sandbox.sh "$ID" -- /bin/sh /work/extract.sh

# The authors' archive is unpacked. This entry has no source patch step.
python3 tools/verify_sources.py manifest "$SCR/Fortran/Sp" > "$SCR/manifest.pre"
python3 tools/verify_sources.py manifest "$SCR/Fortran/Sp" > "$SCR/manifest.mid"

# Source-preserving build workaround for the broken Makefile path and absent f77 alias.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; cd /work/Fortran/Sp/Drivers; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -o driver driver.f ../Src/src.f; /work/bin/micromamba run -p /work/env ./driver > /work/Res'

python3 tools/verify_sources.py manifest "$SCR/Fortran/Sp" > "$SCR/manifest.post"

# Keep the claimed reference and concise run evidence with the report.
mkdir -p "$here/evidence"
cp "$SCR/Fortran/Sp/Drivers/res" "$here/evidence/reference-res.txt"
cp "$SCR/Res" "$here/evidence/recipe-output.txt"
cp "$SCR/365.gz" "$here/evidence/365.gz"
cp "$SCR/micromamba-version.txt" "$here/evidence/micromamba-version.txt"
cp "$SCR/toolchain-version.txt" "$here/evidence/toolchain-version.txt"
cp "$SCR/manifest.pre" "$here/evidence/manifest.pre"
cp "$SCR/manifest.mid" "$here/evidence/manifest.mid"
cp "$SCR/manifest.post" "$here/evidence/manifest.post"
awk '/TEST01:/,/TEST02:/ { if ($0 ~ /Final estimate ZE/) { print "VALUE TEST01 real component of final estimate ZE " $5; exit } }' "$SCR/Res"
