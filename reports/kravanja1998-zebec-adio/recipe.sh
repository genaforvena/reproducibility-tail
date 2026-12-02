#!/usr/bin/env bash
# Rebuild the authors' ZEBEC listing and run the paper's Test Run 1.
# The official CPC archive is one compressed fixed-form listing with non-code
# catalog text before the program and four printed test outputs after it. The
# only patch extracts the verbatim source range checked by verify_sources.py.
set -euo pipefail
ID=kravanja1998-zebec-adio
URL=https://data.mendeley.com/public-files/datasets/527zgv5hxt/files/f2b9f861-bd97-4077-9dd5-3a6b9bc4d4ce/file_downloaded
SHA=8f575438cafe6326b09924a687b5607e50f09d65dcfcd1813796665b79dd24dd
FC=/work/gfortran-env/bin/x86_64-conda-linux-gnu-gfortran
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E"
cd "$root"

tools/sandbox.sh --fetch "$ID" -- bash -c "set -euo pipefail
rm -rf /work/tree /work/bin /work/mamba /work/gfortran-env
mkdir -p /work/tree /work/bin
curl -fLsS -o /work/adio_v1_0.gz '$URL'
echo '$SHA  /work/adio_v1_0.gz' | sha256sum -c -
gzip -dc /work/adio_v1_0.gz > /work/tree/adio.f
curl -fLsS https://micro.mamba.pm/api/micromamba/linux-64/2.10.0 | tar -xj -C /work/bin --strip-components=1 bin/micromamba
test \"\$(/work/bin/micromamba --version)\" = 2.10.0
MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/gfortran-env -c conda-forge gfortran_linux-64=16.2.0
$FC --version" > "$E/fetch.log" 2>&1
# Manifest the unmodified listing, then extract the exact source range.
python3 tools/verify_sources.py manifest "$SCR/tree" > "$SCR/manifest.pre"
cp "$SCR/manifest.pre" "$E/manifest.pre"
tools/sandbox.sh "$ID" -- bash -c 'set -euo pipefail; rm -rf /work/build; cp -a /work/tree /work/build; sed -n "5,6958p" /work/build/adio.f > /work/build/zebec.f'
python3 tools/verify_sources.py manifest "$SCR/build" > "$SCR/manifest.mid"
cp "$SCR/manifest.mid" "$E/manifest.mid"

# Authors' source build; no edits occur between the mid and post manifests.
tools/sandbox.sh "$ID" -- bash -c 'set -euo pipefail; cd /work/build && /work/gfortran-env/bin/x86_64-conda-linux-gnu-gfortran -std=legacy -ffixed-form -ffixed-line-length-72 -o zebec zebec.f'
python3 tools/verify_sources.py manifest "$SCR/build" > "$SCR/manifest.post"
cp "$SCR/manifest.post" "$E/manifest.post"
tools/sandbox.sh "$ID" -- bash -c 'set -euo pipefail; cd /work/build && ./zebec > /work/run1.out 2>&1'
tools/sandbox.sh "$ID" -- cat /work/run1.out > "$E/run1.out"
sha256sum "$E/run1.out" > "$E/run1.sha256"

python3 tools/verify_sources.py record --repo . --id "$ID" --pre "$SCR/manifest.pre" --mid "$SCR/manifest.mid" --post "$SCR/manifest.post" \
  --command "$FC -std=legacy -ffixed-form -ffixed-line-length-72 -o zebec zebec.f" \
  --archive-file "$SCR/tree/adio.f" --range 5:6958 --extracted zebec.f > "$E/record.log" 2>&1

python3 -I - "$E/run1.out" <<'PY'
import re, sys
s = open(sys.argv[1], encoding="utf-8").read()
m = re.search(r"Z\s*=\s*\(\s*[-+0-9.]+\s*,\s*([-+0-9.]+)\s*\)", s)
if not m:
    raise SystemExit("authors' output has no final approximate zero")
print(f"VALUE test run 1 imaginary zero {float(m.group(1)):.15f}")
PY
