#!/usr/bin/env bash
# Rebuild and rerun the authors' Fortran 95 test program for TOMS Algorithm 877.
set -euo pipefail
ID=kodama2008-cylindrical-functions-877
URL=https://netlib.org/toms/877.zip
SHA=b62faf3d8f6c467bb8889583b3a609a45b617921e2d864f0e8122d5907105e72
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo '== fetch pinned Netlib archive and install gfortran 14.2.0 in sandbox scratch'
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; rm -rf /work/pre /work/bin /work/fortran /work/mamba /work/mm.tar.bz2 /work/877.zip; mkdir -p /work/pre /work/bin; curl -fsSL -o /work/877.zip '$URL'; echo '$SHA  /work/877.zip' | sha256sum -c -; python3 -c 'import zipfile;zipfile.ZipFile(\"/work/877.zip\").extractall(\"/work/pre\")'; curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; tar -xjf /work/mm.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; test \"\$(/work/bin/micromamba --version)\" = 2.10.0; MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/fortran -c conda-forge gfortran_linux-64=14.2.0; /work/fortran/bin/x86_64-conda-linux-gnu-gfortran --version | head -1"

echo '== authors documented build: concatenate pack_bes.f95 then test_program.f95; compile and run full program'
tools/sandbox.sh "$ID" -- sh -c 'set -e; cd /work/pre/877/Fortran95/Dp; cat Src/pack_bes.f95 Drivers/test_program.f95 > /work/test_program.f95; /work/fortran/bin/x86_64-conda-linux-gnu-gfortran /work/test_program.f95 -o /work/test_program; cd /work; /usr/bin/time -p /work/test_program > /work/program.stdout 2> /work/run.stderr; cp /work/test_program_08.out /work/result.out; cat /work/result.out'

python3 - "$E/recipe-run.log" <<'PY'
import re, sys
text = open(sys.argv[1], encoding="utf-8", errors="replace").read()
section = text.split("== authors documented build", 1)[-1]
m = re.search(r"^\s*\(1\)\s+([0-9.E+-]+)", section, re.M)
if not m:
    raise SystemExit("Test 1 equation (1) value missing from authors' output")
print("VALUE TEST1_EQ1_WRONSKIAN_ERR_MAX " + m.group(1).replace("E", "e"))
PY
