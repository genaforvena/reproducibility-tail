#!/usr/bin/env bash
# Rebuild and rerun the authors' HFBRAD source and bundled 150Sn input.
set -euo pipefail
ID=bennaceur2005-hfbrad-150sn
URL=https://data.mendeley.com/public-api/zip/4vzsg8tbr6/download/1
OUTER_SHA=f456b2aed515d38d42a61de0aaeea642d4a34e2c4eba69cc594d88760f47bb83
ARCHIVE_SHA=df8f616aabe94a50b8bb87c4b6c3e05c796862ac713fd5f7252252f91b993626
MM_SHA=9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b
EXPECT=-1131.863
TOL=0.0005
NAME='150Sn Dirichlet total binding energy (MeV)'
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E" "$SCR"
cd "$root"
exec > >(tee "$LOG") 2>&1
cp "$E/compiler-lock.txt" "$SCR/compiler-lock.txt"

echo '== fetch and verify the CPC artifact and pinned compiler environment'
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; cd /work; rm -rf source run1 run2 bin mamba fortran; curl -fLsS --retry 2 --connect-timeout 20 --max-time 120 -o artifact-wrapper.zip '$URL'; echo '$OUTER_SHA  artifact-wrapper.zip' | sha256sum -c -; python3 -c 'import zipfile; z=zipfile.ZipFile(\"/work/artifact-wrapper.zip\"); names=[n for n in z.namelist() if n.endswith(\"advm_v1_0.tar.gz\")]; assert len(names)==1; data=z.read(names[0]); open(\"/work/advm_v1_0.tar.gz\",\"wb\").write(data)'; echo '$ARCHIVE_SHA  advm_v1_0.tar.gz' | sha256sum -c -; mkdir -p /work/source /work/bin; tar -xzf /work/advm_v1_0.tar.gz -C /work/source; curl -fLsS --retry 2 --connect-timeout 20 --max-time 120 -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/2.10.0; echo '$MM_SHA  /work/mm.tar.bz2' | sha256sum -c -; tar -xjf /work/mm.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/fortran -f /work/compiler-lock.txt; /work/bin/micromamba run -p /work/fortran x86_64-conda-linux-gnu-gfortran --version | head -n 1; mkdir -p /work/run1 /work/run2; cp /work/source/hfb.input /work/run1/; cp /work/source/hfb.input /work/run2/; cd /work/run1; /work/fortran/bin/x86_64-conda-linux-gnu-gfortran -O2 /work/source/hfbrad.f90 -o hfbrad; ./hfbrad > /work/pass1.log 2>&1; cp hfb.summary /work/pass1.summary; cd /work/run2; /work/fortran/bin/x86_64-conda-linux-gnu-gfortran -O0 /work/source/hfbrad.f90 -o hfbrad; ./hfbrad > /work/pass2.log 2>&1; cp hfb.summary /work/pass2.summary; cp /work/pass1.log /work/pass1-stdout.txt; cp /work/pass2.log /work/pass2-stdout.txt; cp /work/pass1.summary /work/pass1-summary.txt; cp /work/pass2.summary /work/pass2-summary.txt; sha256sum /work/source/hfbrad.f90 /work/source/hfb.input /work/source/hfb.output > /work/source-hashes.txt"
cp "$SCR/pass1-stdout.txt" "$E/pass1-stdout.txt"
cp "$SCR/pass2-stdout.txt" "$E/pass2-stdout.txt"
cp "$SCR/pass1-summary.txt" "$E/pass1-summary.txt"
cp "$SCR/pass2-summary.txt" "$E/pass2-summary.txt"
cp "$SCR/source-hashes.txt" "$E/source-hashes.txt"

echo '== compare both original-code runs with the registered paper value'
python3 -I - "$E/pass1-summary.txt" "$E/pass2-summary.txt" "$EXPECT" "$TOL" "$NAME" <<'PY' | tee "$E/values.txt"
import sys

path1, path2, expected, tolerance, name = sys.argv[1:]
expected, tolerance = float(expected), float(tolerance)
values = []
for path in (path1, path2):
    rows = [line.split() for line in open(path, encoding="utf-8") if line.strip() and not line.startswith("#")]
    if len(rows) != 1 or len(rows[0]) < 17:
        raise SystemExit(f"expected one HFBRAD summary row in {path}")
    values.append(float(rows[0][16]))
if any(abs(value - expected) > tolerance for value in values):
    raise SystemExit(f"outside registered tolerance: {values}; expected {expected} +/- {tolerance}")
if abs(values[0] - values[1]) > tolerance:
    raise SystemExit(f"the two original-code runs disagree: {values}")
print(f"VALUE {name} {values[0]:.10f}")
PY
echo "== complete; both passes used the authors' source and bundled input"
