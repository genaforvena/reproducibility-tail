#!/usr/bin/env bash
# Rebuild the authors' unchanged SRFPACK and TRIPACK sources and run their driver.
set -euo pipefail
ID=renka1996-srfpack-752
SHA752=8498c5eed29ae3b10033d5fd1a998d4c8dc93b88b0068e25249d40b51af08ae0
SHA751=d0ffe23c752698fc288affdba3efd2e4745661d4dee3fbdf277f2c04b33e436c
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
cd "$root"
rm -rf "$SCR"

# Fetch the registered SRFPACK archive and the required Netlib TRIPACK library;
# install the pinned compiler in scratch during the network-enabled step.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail
cd /work
curl -fL --retry 2 -o 752.gz https://www.netlib.org/toms/752.gz
echo '$SHA752  752.gz' | sha256sum -c -
gunzip -c 752.gz > 752.shar
curl -fL --retry 2 -o 751.gz https://www.netlib.org/toms/751.gz
echo '$SHA751  751.gz' | sha256sum -c -
gunzip -c 751.gz > 751.shar
curl -fLs --retry 2 https://micro.mamba.pm/api/micromamba/linux-64/latest -o micromamba.tar.bz2
tar -xjf micromamba.tar.bz2 -C /work bin/micromamba
/work/bin/micromamba --version > micromamba-version.txt
/work/bin/micromamba create -y -q -p /work/env -c conda-forge 'gfortran_linux-64=16.2.0' > compiler-install.txt 2>&1
/work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran --version | head -n 1 > toolchain-version.txt
"

# Extract each public shell archive only inside the no-network sandbox.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail
cd /work
mkdir -p source tripack
python3 -c "from pathlib import Path; s=Path(\"752.shar\").read_text(); Path(\"extract752.sh\").write_text(s[s.index(\"#! /bin/sh\"):])"
(cd source && /bin/sh ../extract752.sh > /work/extract752.log 2>&1)
python3 -c "from pathlib import Path; s=Path(\"751.shar\").read_text(); Path(\"extract751.sh\").write_text(s[s.index(\"#! /bin/sh\"):])"
(cd tripack && /bin/sh ../extract751.sh > /work/extract751.log 2>&1)'

# Record the first, documented-style f77 attempt before retrying with the installed compiler.
tools/sandbox.sh "$ID" -- bash -lc 'set +e
cd /work/source/Drivers/Fortran77/Sp
f77 -o /work/driver driver.f /work/source/Src/Fortran77/Sp/srfpack.f /work/tripack/Src/Fortran77/Sp/src.f > /work/original-attempt.txt 2>&1
status=$?
echo "exit=$status" >> /work/original-attempt.txt
exit 0'

# Compile and run the authors' driver and sources without source edits or flags.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail
cd /work/source/Drivers/Fortran77/Sp
/work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -o /work/driver driver.f /work/source/Src/Fortran77/Sp/srfpack.f /work/tripack/Src/Fortran77/Sp/src.f > /work/compile.txt 2>&1
cd /work
./driver > run-output.txt 2>&1
'
cp "$SCR/752.gz" "$here/evidence/752.gz"
cp "$SCR/751.gz" "$here/evidence/751.gz"
cp "$SCR/source/Drivers/Fortran77/Sp/RES" "$here/evidence/reference-RES.txt"
cp "$SCR/RES" "$here/evidence/computed-RES.txt"
cp "$SCR/original-attempt.txt" "$here/evidence/original-attempt.txt"
cp "$SCR/compiler-install.txt" "$here/evidence/compiler-install.txt"
cp "$SCR/toolchain-version.txt" "$here/evidence/toolchain-version.txt"
cp "$SCR/micromamba-version.txt" "$here/evidence/micromamba-version.txt"
cp "$SCR/compile.txt" "$here/evidence/compile.txt"
python3 - "$SCR/RES" <<'PY'
import pathlib, re, sys
text = pathlib.Path(sys.argv[1]).read_text()
matches = re.findall(r"ZGRADG/GETSIG Test:  Maximum interpolation error =\s*(\S+)", text)
if len(matches) != 1:
    raise SystemExit(f"expected exactly one ZGRADG/GETSIG value, found {len(matches)}")
print("VALUE ZGRADG/GETSIG maximum interpolation error (shipped RES) " + matches[0])
PY
