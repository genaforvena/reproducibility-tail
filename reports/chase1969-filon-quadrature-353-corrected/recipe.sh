#!/usr/bin/env bash
# Rebuild the unchanged TOMS 353 driver, correcting only its broken source path.
set -euo pipefail
ID=chase1969-filon-quadrature-353-corrected
URL=https://netlib.org/toms/353.gz
SHA=a69ff94a77bb13dcf27a63f3b5a82ceb6a69aa8b9f29d63e9ea7dc9caa521ec0
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
cd "$root"
rm -rf "$SCR"

# Fetch and hash-check the registered archive inside the network-enabled sandbox.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail
cd /work
curl -fL --retry 2 -o 353.gz '$URL'
echo '$SHA  353.gz' | sha256sum -c -
gzip -dc 353.gz > 353.shar
"

# Extract the archive's shell script only inside the sandbox.
tools/sandbox.sh "$ID" -- python3 -c 'p="/work/353.shar"; s=open(p).read(); open("/work/extract.sh","w").write(s[s.index("#! /bin/sh"):])'
tools/sandbox.sh "$ID" -- /bin/sh /work/extract.sh

# Record the pristine source immediately after unpacking.
python3 tools/verify_sources.py manifest "$SCR/Fortran/Sp" > "$SCR/manifest.pre"

# First try the authors' Makefile with the host's missing default Fortran compiler.
tools/sandbox.sh "$ID" -- bash -lc 'cd /work/Fortran/Sp/Drivers; make' > "$SCR/original-attempt.txt" 2>&1 || true

# G1: install the missing compiler in scratch during a network-enabled fetch step.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail
cd /work
curl -fLs --retry 2 https://micro.mamba.pm/api/micromamba/linux-64/latest -o micromamba.tar.bz2
tar -xjf micromamba.tar.bz2 -C /work bin/micromamba
/work/bin/micromamba --version > micromamba-version.txt
/work/bin/micromamba create -y -q -p /work/fortran -c conda-forge 'gfortran_linux-64=13.2.0' make
/work/bin/micromamba run -p /work/fortran x86_64-conda-linux-gnu-gfortran --version | head -n 1 > toolchain-version.txt
/work/bin/micromamba list -p /work/fortran --explicit > environment.lock
"

# Retry the authors' Makefile after installing gfortran; it exposes its wrong src.f path.
tools/sandbox.sh "$ID" -- bash -lc 'cd /work/Fortran/Sp/Drivers; /work/bin/micromamba run -p /work/fortran make F77=/work/fortran/bin/x86_64-conda-linux-gnu-gfortran' > "$SCR/make-retry.txt" 2>&1 || true

# No source patch is needed; take the mid manifest immediately before the corrected build.
python3 tools/verify_sources.py manifest "$SCR/Fortran/Sp" > "$SCR/manifest.mid"

# Compile the authors' unchanged driver and source, then run the shipped test driver.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; cd /work/Fortran/Sp/Drivers; /work/bin/micromamba run -p /work/fortran x86_64-conda-linux-gnu-gfortran -o driver driver.f ../Src/src.f; /work/bin/micromamba run -p /work/fortran ./driver > /work/Res'

python3 tools/verify_sources.py manifest "$SCR/Fortran/Sp" > "$SCR/manifest.post"

# Keep the exact build command and verify that the build changed no source bytes.
python3 tools/verify_sources.py record --repo . --id "$ID" --pre "$SCR/manifest.pre" --mid "$SCR/manifest.mid" --post "$SCR/manifest.post" \
  --command "tools/sandbox.sh \"\$ID\" -- bash -lc 'set -euo pipefail; cd /work/Fortran/Sp/Drivers; /work/bin/micromamba run -p /work/fortran x86_64-conda-linux-gnu-gfortran -o driver driver.f ../Src/src.f; /work/bin/micromamba run -p /work/fortran ./driver > /work/Res'"

mkdir -p "$here/evidence"
cp "$SCR/353.gz" "$here/evidence/353.gz"
cp "$SCR/Fortran/Sp/Drivers/res" "$here/evidence/reference-res.txt"
cp "$SCR/Res" "$here/evidence/recipe-output.txt"
cp "$SCR/original-attempt.txt" "$here/evidence/original-attempt.txt"
cp "$SCR/make-retry.txt" "$here/evidence/make-retry.txt"
cp "$SCR/micromamba-version.txt" "$here/evidence/micromamba-version.txt"
cp "$SCR/toolchain-version.txt" "$here/evidence/toolchain-version.txt"
cp "$SCR/environment.lock" "$here/evidence/environment.lock"
awk '$1 == "1:" && $2 == "1" { print "VALUE FSER1 approximate integral, F(X)=1, M=1 " $3; exit }' "$SCR/Res"
