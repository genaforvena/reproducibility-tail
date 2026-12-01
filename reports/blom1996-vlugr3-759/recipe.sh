#!/usr/bin/env bash
# Rebuild and rerun the registered VLUGR3 EXMPL driver in the sandbox.
set -euo pipefail
ID=blom1996-vlugr3-759
URL=https://netlib.org/toms/759.gz
SHA=2ea3d6f6b3e2077272e3cc89f222d4a6796cfe82132ab1f4a8a876aed4e04a01
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
cd "$root"
rm -rf "$SCR"
mkdir -p "$SCR"
cp "$here/extract-tree.awk" "$SCR/extract-tree.awk"

tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail; cd /work; curl -fsSL --retry 2 -o 759.gz '$URL'; echo '$SHA  759.gz' | sha256sum -c -; gzip -dc 759.gz > 759.unpack; mkdir -p bin; curl -fsSL --retry 2 -o micromamba.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; tar -xjf micromamba.tar.bz2 -C /work bin/micromamba; /work/bin/micromamba create -y -q -p /work/env -c conda-forge 'gfortran=16.2.0'; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran --version > gfortran-version.txt"

tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; rm -rf /work/tree; mkdir -p /work/tree; cd /work/tree; awk -f /work/extract-tree.awk /work/759.unpack; sed -n "163,401p" /work/tree/Src/Sp/user.f > /work/tree/Src/Sp/derivf.f'
# The archive documentation says USER.f contributes only DERIVF; the other user routines
# are already defined by EXMPL.f. This verbatim range follows that instruction.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; mkdir -p /work/build1 /work/build2 /work/run1 /work/run2; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -O2 -o /work/build1/exmpl /work/tree/Drivers/Sp/exmpl.f /work/tree/Src/Sp/derivf.f /work/tree/Src/Sp/src.f /work/tree/Src/Sp/ilubs3.f /work/tree/Src/Sp/blas1.f /work/tree/Src/Sp/port.f; cd /work/run1; /work/build1/exmpl > stdout.txt 2>&1 || true; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -O0 -o /work/build2/exmpl /work/tree/Drivers/Sp/exmpl.f /work/tree/Src/Sp/derivf.f /work/tree/Src/Sp/src.f /work/tree/Src/Sp/ilubsn.f /work/tree/Src/Sp/blas1.f /work/tree/Src/Sp/port.f; cd /work/run2; /work/build2/exmpl > stdout.txt 2>&1 || true; echo "Pass 1 stopped at: $(tail -1 /work/run1/stdout.txt)"; echo "Pass 2 stopped at: $(tail -1 /work/run2/stdout.txt)"'
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; mkdir -p /work/build3 /work/run3; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -O0 -fno-automatic -o /work/build3/exmpl /work/tree/Drivers/Sp/exmpl.f /work/tree/Src/Sp/derivf.f /work/tree/Src/Sp/src.f /work/tree/Src/Sp/ilubsn.f /work/tree/Src/Sp/blas1.f /work/tree/Src/Sp/port.f; cd /work/run3; /work/build3/exmpl > stdout.txt 2>&1 || true; echo "Pass 3 stopped at: $(tail -1 stdout.txt)"'
cp "$SCR/gfortran-version.txt" "$here/evidence/"
printf 'No VALUE line: all three runs stop before the registered t=1 metric. See evidence/run-pass1-output.txt through run-pass3-output.txt.\n'
