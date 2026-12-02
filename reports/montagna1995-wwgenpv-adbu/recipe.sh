#!/usr/bin/env bash
set -euo pipefail
ID=montagna1995-wwgenpv-adbu
URL=https://elsevier.digitalcommonsdata.com/public-api/zip/3gvcw8636m/download/1
SHA=2ea265b323bde1a7cefca267301590f69d0c0b2e04639033c0e969ac950ae7cc
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
IMPL="$here/impl"
SCR="/mnt/mishe-scratch/reproducibility-tail/$ID"
mkdir -p "$E"
cd "$root"
rm -rf "$SCR"

# Fetch and pin the CPC source archive; install the recorded Fortran compiler.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -e; curl -fsSL --connect-timeout 15 --max-time 120 -o /work/ADBU.zip '$URL'; echo '$SHA  /work/ADBU.zip' | sha256sum -c -; if ! test -x /work/bin/micromamba; then curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; mkdir -p /work/bin; tar -xjf /work/mm.tar.bz2 -C /work bin/micromamba; fi; if ! test -x /work/env/bin/gfortran; then /work/bin/micromamba create -y -q -p /work/env -r /work/mamba -c conda-forge gfortran=16.2.0; fi; /work/env/bin/gfortran --version | head -1 > /work/compiler.txt; unzip -p /work/ADBU.zip '*/adbu_v1_0.gz' > /work/adbu_v1_0.gz; gzip -dc /work/adbu_v1_0.gz > /work/ADBU.listing; sed -n '48,2159p' /work/ADBU.listing > /work/WWGENPV.f"
tools/sandbox.sh "$ID" -- cat /work/ADBU.zip > "$E/ADBU.zip"
tools/sandbox.sh "$ID" -- cat /work/ADBU.listing > "$E/adbu_v1_0.listing"
tools/sandbox.sh "$ID" -- cat /work/compiler.txt > "$E/compiler.txt"

# G1: the combined authors' listing is tried unchanged and fails on its
# listing headers, sequence markers and appended command/data sections.
tools/sandbox.sh "$ID" -- bash -lc 'set +e; /work/env/bin/gfortran -x f77 -ffixed-form -std=legacy -o /work/wwgenpv-original /work/ADBU.listing > /work/original-attempt.log 2>&1; rc=$?; echo ORIGINAL_EXIT=$rc; exit 0' > "$E/original-attempt.log" 2>&1
tools/sandbox.sh "$ID" -- cat /work/original-attempt.log > "$E/original-attempt.log"

# Compile the verbatim WWGENPV source range with no-op HBOOK output routines.
cp "$IMPL/hbook_stubs.f" "$SCR/hbook_stubs.f"
tools/sandbox.sh "$ID" -- bash -lc '/work/env/bin/gfortran -ffixed-form -ffixed-line-length-72 -std=legacy -o /work/wwgenpv /work/WWGENPV.f /work/hbook_stubs.f' > "$E/build.log" 2>&1

# Sample 2 job-control values as shipped in the archive.
set +e
SANDBOX_WALL_SECONDS=600 tools/sandbox.sh "$ID" -- bash -lc 'cd /work && printf "G\n176.D0\n10000\n1\nY\n2\n128.07D0\nN\n" | ./wwgenpv > run.out'
run_rc=$?
echo "SANDBOX_EXIT=$run_rc" > "$E/sandbox-exit.txt"
set -e
tools/sandbox.sh "$ID" -- cat /work/run.out > "$E/run.out"

python3 - "$E/run.out" <<'PY'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
m = re.search(r"XSECT\s*=\s*([0-9.]+)\s*\+\-\s*([0-9.]+)\s*\(PB\)", text)
if not m:
    raise SystemExit("sample 2 cross section not found in run output")
print(f"VALUE sample 2 unweighted cross section {m.group(1)}")
PY
