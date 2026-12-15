#!/usr/bin/env bash
# Fetch the authors' MINPACK sources and file06 manual, attempt the source-only
# build first, then transcribe the manual's LMDER1 section 9 example and run it.
set -euo pipefail
ID=minpack-lmder1-example
URL=https://netlib.org/minpack
MANUAL_SHA=659f7a584aaaf446bb708b322abd5cc077a6fde1a0d6a45e7be01a4e049e3fb1
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E" "$SCR"
cd "$root"
exec > >(tee "$E/recipe-run.log") 2>&1

$root/tools/sandbox.sh --fetch "$ID" -- sh -c "set -eu; rm -rf /work/src /work/fortran /work/mamba /work/bin /work/file06; mkdir -p /work/src /work/bin; \
  curl -fsSL '$URL/ex/file06' -o /work/file06; \
  echo '$MANUAL_SHA  /work/file06' | sha256sum -c -; \
  cd /work/src; \
  for f in lmder1 lmder lmpar qrfac qrsolv dpmpar enorm; do curl -fsSL '$URL/'\$f'.f' -o \$f.f; done; \
  echo 'bd9bec43c803c20ab523410cd55476833bec63c96b10088c0d87c2a7c1df6ec4  lmder1.f' | sha256sum -c -; \
  echo 'bcb863d4e71751e9c2e8bc163f3606823b206d4ded525645704238694d4b2cca  lmder.f' | sha256sum -c -; \
  echo '01495a05ec1c0ba4ec3ace1f8f5e0db0eb5a2b8cc38991213792083005d73b3a  lmpar.f' | sha256sum -c -; \
  echo '8183b99d4550d2f20b1ffc7456d0afa756e9d0ac3d8976148628416632b3aa42  qrfac.f' | sha256sum -c -; \
  echo '768eb92e2d4d257f81202b8de83d30e390ca92a0763e96b59175aee02bf45e7f  qrsolv.f' | sha256sum -c -; \
  echo '5c56b40119ddb0d00f60730a2f6ad8ceaac70422172b51af8dbde3944b324e7e  dpmpar.f' | sha256sum -c -; \
  echo 'c8ec66eeb809e5a1a8c896037597c73bd8966511a3b028fcc1f8be0e47310dd7  enorm.f' | sha256sum -c -; \
  if ! command -v gfortran >/dev/null 2>&1; then \
    curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; \
    tar -xjf /work/mm.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; \
    MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/fortran -c conda-forge gfortran_linux-64; \
    ln -s /work/fortran/bin/x86_64-conda-linux-gnu-gfortran /work/bin/gfortran; \
  fi; gfortran --version | head -1 > /work/gfortran-version.txt" \
  > "$E/fetch.log" 2>&1
cat "$E/fetch.log"
$root/tools/sandbox.sh "$ID" -- cat /work/gfortran-version.txt > "$E/gfortran-version.txt"

echo '== original attempt: compile the fetched MINPACK sources without an added driver'
$root/tools/sandbox.sh "$ID" -- sh -c 'rm -f /work/src/example.f /work/src/original; cd /work/src; gfortran -o original *.f' > "$E/original-attempt.log" 2>&1 || true
cat "$E/original-attempt.log"

echo '== extract the documented LMDER1 example and build the authors\047 routines'
cp "$here/impl/extract_example.py" "$SCR/extract_example.py"
"$root/tools/sandbox.sh" "$ID" -- python3 /work/extract_example.py /work/file06 /work/src/example.f
$root/tools/sandbox.sh "$ID" -- sh -c 'cd /work/src && gfortran -o lmder1-example example.f lmder1.f lmder.f lmpar.f qrfac.f qrsolv.f dpmpar.f enorm.f'
cp "$SCR/src/example.f" "$E/example.f"
cp "$SCR/file06" "$E/file06"
cp "$SCR/src"/*.f "$E/"

echo '== run the LMDER1 manual example inside the sandbox'
$root/tools/sandbox.sh "$ID" -- sh -c 'cd /work/src && ./lmder1-example' > "$E/run.log" 2>&1
cat "$E/run.log"
python3 -I - "$E/run.log" <<'PY'
import re, sys
s = open(sys.argv[1]).read()
m = re.search(r"FINAL L2 NORM OF THE RESIDUALS\s+([0-9.]+D[+-][0-9]+)", s)
if not m:
    raise SystemExit("expected residual norm not found")
v = float(m.group(1).replace("D", "E"))
print(f"VALUE LMDER1 example final L2 residual norm {v:.10f}")
PY
