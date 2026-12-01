#!/usr/bin/env bash
set -euo pipefail
ID=piessens1991-quadpack-691
URL=https://netlib.org/toms/691.gz
SHA=01b45773f813b674e036401bcc01a8523aa94cd6a1f65700d2bf194630ca0af2
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E"
cd "$root"
exec > >(tee "$E/recipe-run.log") 2>&1
rm -rf "$SCR"

# Fetch the authors' archive and both compiler environments inside sandbox scratch.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail
mkdir -p /work/tree
curl -fsSL --retry 2 -o /work/691.gz '$URL'
echo '$SHA  /work/691.gz' | sha256sum -c -
gzip -dc /work/691.gz > /work/tree/691.f
curl -fsSL --retry 2 -o /work/micromamba.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest
tar -xjf /work/micromamba.tar.bz2 -C /work bin/micromamba
/work/bin/micromamba --version > /work/micromamba-version.txt
/work/bin/micromamba create -y -q -p /work/env16 -c conda-forge 'gfortran=16.2.0'
/work/bin/micromamba create -y -q -p /work/env12 -c conda-forge 'gfortran=12.4.0'
/work/bin/micromamba run -p /work/env16 gfortran --version | head -n 1 > /work/compiler16.txt
/work/bin/micromamba run -p /work/env12 gfortran --version | head -n 1 > /work/compiler12.txt
"

# Preserve the authors' original packaging failure before applying the verbatim extraction.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; cd /work/tree; set +e; /work/bin/micromamba run -p /work/env16 gfortran -std=legacy -o direct 691.f > original-attempt.log 2>&1; rc=$?; set -e; printf "gfortran -std=legacy -o direct 691.f\nexit=%s\n" "$rc" >> original-attempt.log; test "$rc" -ne 0'
cp "$SCR/691.gz" "$E/691.gz"
cp "$SCR/tree/original-attempt.log" "$E/original-attempt.txt"
cp "$SCR/micromamba-version.txt" "$E/micromamba-version.txt"
cp "$SCR/compiler16.txt" "$E/compiler-16.txt"
cp "$SCR/compiler12.txt" "$E/compiler-12.txt"
python3 -I tools/verify_sources.py manifest "$SCR/tree" > "$SCR/manifest.pre"

# Extraction patch: the archive documents lines 88-2439 as the double precision auxiliary,
# quadrature and test-driver source files combined. This copies one contiguous range unchanged.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; cd /work/tree; sed -n "88,2439p" 691.f > dtest.f'
python3 -I tools/verify_sources.py manifest "$SCR/tree" > "$SCR/manifest.mid"

# Build commands recorded by verify_sources.py record; source bytes remain unchanged.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; cd /work/tree; /work/bin/micromamba run -p /work/env16 gfortran -std=legacy -o dtest16 dtest.f'
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; cd /work/tree; /work/bin/micromamba run -p /work/env12 gfortran -std=legacy -o dtest12 dtest.f'
python3 -I tools/verify_sources.py manifest "$SCR/tree" > "$SCR/manifest.post"
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; cd /work/tree; ./dtest16 > /work/run-16.txt 2>&1; ./dtest12 > /work/run-12.txt 2>&1'
cp "$SCR/run-16.txt" "$E/run-16.txt"
cp "$SCR/run-12.txt" "$E/run-12.txt"
sed -n '2339,2387p' "$SCR/tree/691.f" > "$E/shipped-dtest-block.f"
cp "$SCR/manifest.pre" "$E/manifest.pre"
cp "$SCR/manifest.mid" "$E/manifest.mid"
cp "$SCR/manifest.post" "$E/manifest.post"

python3 -I - "$E/run-16.txt" "$E/run-12.txt" <<'PY'
import re, sys
pattern = re.compile(r"^\s*10\*\*\(\s*-\s*13\s*\)\s+\d+\s+\S+\s+(\d+)\s+(-?\d+\.\d+)\s*$", re.M)
values = []
for path in sys.argv[1:]:
    text = open(path, encoding="utf-8").read()
    section = text.split("TEST OF DQXGS", 1)[1].split("TEST OF DQXG", 1)[0]
    rows = pattern.findall(section)
    if len(rows) != 1:
        raise SystemExit(f"could not locate unique DQXGS RTOL=1e-13 row in {path}")
    ier, value = rows[0]
    values.append((float(value), int(ier)))
if values[0] != values[1]:
    raise SystemExit(f"compiler runs differ: {values}")
if values[0] != (-0.606788530248796, 4):
    raise SystemExit(f"unexpected DQXGS value/IER: {values[0]}")
print(f"compiler 16.2.0: value={values[0][0]:.15f} IER={values[0][1]}")
print(f"compiler 12.4.0: value={values[1][0]:.15f} IER={values[1][1]}")
print(f"VALUE DQXGS integral estimate at RTOL=1e-13 {values[0][0]:.15f}")
PY

python3 -I tools/verify_sources.py record --repo . --id "$ID" \
  --pre "$SCR/manifest.pre" --mid "$SCR/manifest.mid" --post "$SCR/manifest.post" \
  --command '/work/bin/micromamba run -p /work/env16 gfortran -std=legacy -o dtest16 dtest.f' \
  --command '/work/bin/micromamba run -p /work/env12 gfortran -std=legacy -o dtest12 dtest.f' \
  --archive-file "$SCR/tree/691.f" --range 88:2439 --extracted dtest.f
