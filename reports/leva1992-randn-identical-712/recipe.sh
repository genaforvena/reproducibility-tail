#!/usr/bin/env bash
# Rebuild and rerun Leva's ACM TOMS 712 RTEST driver. All untrusted program
# builds and runs use tools/sandbox.sh; only the fetch step has network access.
set -euo pipefail
ID=leva1992-randn-identical-712
URL=https://www.netlib.org/toms/712.gz
SHA=fd8c8d1ddd497330ac1729a438f2f6aa04a85eec49a64b1349a23d4e2f2a4f3c
G=/work/env/bin/gfortran
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E" "$E/manifests"
cd "$root"

echo '== fetch and pin original archive; install gfortran in scratch if absent'
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; mkdir -p /work/raw /work/bin; \
  curl -fsSL -o /work/raw/712.gz '$URL'; \
  echo '$SHA  /work/raw/712.gz' | sha256sum -c -; gunzip -kf /work/raw/712.gz; \
  test -x /work/bin/micromamba || { curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/2.10.0; \
    tar -xjf /work/mm.tar.bz2 -C /work bin/micromamba; }; \
  test \"\$(/work/bin/micromamba --version)\" = 2.10.0; \
  test -x '$G' || /work/bin/micromamba create -y -q -p /work/env -r /work/mamba -c conda-forge gfortran=16.2.0; \
  /work/bin/micromamba --version; '$G' --version | head -1" > "$E/fetch.log" 2>&1
cat "$E/fetch.log"

echo '== G1 original artifact attempt, unchanged: default extension handling'
tools/sandbox.sh "$ID" -- sh -c 'export PATH=/work/env/bin:$PATH; mkdir -p /work/original; cd /work/original; \
  gfortran -o rtest /work/raw/712; echo build_exit=$?' > "$E/original-attempt.log" 2>&1 || true
echo '== G1 retry with explicit fixed-form language, still unchanged'
tools/sandbox.sh "$ID" -- sh -c 'export PATH=/work/env/bin:$PATH; mkdir -p /work/original; cd /work/original; \
  gfortran -x f77 -o rtest /work/raw/712; echo build_exit=$?' >> "$E/original-attempt.log" 2>&1 || true
cat "$E/original-attempt.log"

echo '== unpacked archive source is 712.txt; manifest pre before extraction'
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/pre /work/tree /work/build; mkdir -p /work/pre /work/tree /work/build; \
  cp /work/raw/712 /work/pre/712.txt; cp /work/raw/712 /work/tree/712.txt; cp /work/raw/712 /work/build/712.txt'
python3 -I tools/verify_sources.py manifest "$SCR/pre" > "$E/manifests/manifest.pre"

echo '== extraction patch: copy archive lines 1:197, the complete RTEST and its three routines'
tools/sandbox.sh "$ID" -- sh -c 'sed -n "1,197p" /work/raw/712 > /work/tree/712.f; cp /work/tree/712.f /work/build/712.f'
python3 -I tools/verify_sources.py manifest "$SCR/tree" > "$E/manifests/manifest.mid"

echo '== build extracted original source (fixed-form Fortran)'
tools/sandbox.sh "$ID" -- sh -c 'export PATH=/work/env/bin:$PATH; cd /work/build; gfortran -o rtest 712.f'
python3 -I tools/verify_sources.py manifest "$SCR/tree" > "$E/manifests/manifest.post"

echo '== run the authors\047 RTEST driver with its embedded fixed RANDU table'
tools/sandbox.sh "$ID" -- sh -c 'cd /work/build; ./rtest' > "$E/run.log" 2>&1
cat "$E/run.log"
python3 -I - "$E/run.log" <<'PY'
import re, sys
text = open(sys.argv[1], encoding="utf-8", errors="replace").read()
if "As expected, the routines generated identical results." in text:
    value = 0
else:
    match = re.search(r"sequences differ\s+in\s+(\d+) places", text)
    if not match:
        raise SystemExit("RTEST did not print either comparison outcome")
    value = int(match.group(1))
print(f"VALUE unequal output pairs {value}")
PY

echo '== record byte-verified extraction patch'
python3 -I tools/verify_sources.py record --repo . --id "$ID" \
  --pre "$E/manifests/manifest.pre" --mid "$E/manifests/manifest.mid" --post "$E/manifests/manifest.post" \
  --command 'gfortran -o rtest 712.f' \
  --archive-file "$SCR/raw/712" --range 1:197 --extracted 712.f > "$E/record.log" 2>&1
cat "$E/record.log"
