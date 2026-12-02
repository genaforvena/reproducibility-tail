#!/usr/bin/env bash
# Rebuild and run the authors' shipped ex3 target for the registered CADNA paper claim.
# Fetch and compiler installation happen inside the sandbox's network-enabled fetch phase.
set -euo pipefail
ID=jezequel2008-cadna-aeat
URL=https://data.mendeley.com/public-files/datasets/gngr3v5ztr/files/43b06982-6892-4ce2-aa3f-e21499440e2d/file_downloaded
SHA=63fc418d97076f822443a35f89764fbda03e9408b24e1124e7d8101eaf66b8ed
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E" "$SCR"
cd "$root"

# Fetch the official archive and pinned compiler into disposable /work.
tools/sandbox.sh --fetch "$ID" -- bash -c "set -euo pipefail; rm -rf /work/pre /work/dl /work/bin /work/fortran /work/mamba; mkdir -p /work/pre /work/dl /work/bin; python3 -c 'import urllib.request; u=\"$URL\"; h={\"User-Agent\":\"Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 Chrome/131 Safari/537.36\",\"Referer\":\"https://elsevier.digitalcommonsdata.com/datasets/gngr3v5ztr/1\"}; r=urllib.request.urlopen(urllib.request.Request(u,headers=h),timeout=60); b=r.read(); open(\"/work/dl/aeat_v1_0.tar.gz\",\"wb\").write(b); print(\"HTTP\",r.status,\"bytes\",len(b))'; echo '$SHA  /work/dl/aeat_v1_0.tar.gz' | sha256sum -c -; tar xzf /work/dl/aeat_v1_0.tar.gz -C /work/pre; curl -fsSL -o /work/micromamba.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; tar -xjf /work/micromamba.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/fortran -c conda-forge gfortran_linux-64=13.2.0 make=4.4.1; /work/bin/micromamba --version; /work/fortran/bin/x86_64-conda-linux-gnu-gfortran --version; /work/bin/micromamba list -p /work/fortran" > "$E/fetch.log" 2>&1 || { cat "$E/fetch.log"; exit 1; }
python3 -I tools/verify_sources.py manifest "$SCR/pre/cadna_f-0.6.5" > "$SCR/manifest.pre"
cp "$SCR/manifest.pre" "$E/manifest.pre"

# The authors' x86_64 configure path rejects GNU Fortran. The ex3 target in their own Makefile.in
# is independent of CADNA's assembly library; run that shipped target without editing source files.
python3 -I tools/verify_sources.py manifest "$SCR/pre/cadna_f-0.6.5" > "$SCR/manifest.mid"
cp "$SCR/manifest.mid" "$E/manifest.mid"
tools/sandbox.sh "$ID" -- bash -c 'cd /work/pre/cadna_f-0.6.5/examples && make -f Makefile.in FC=/work/fortran/bin/x86_64-conda-linux-gnu-gfortran ex3'
python3 -I tools/verify_sources.py manifest "$SCR/pre/cadna_f-0.6.5" > "$SCR/manifest.post"
cp "$SCR/manifest.post" "$E/manifest.post"

tools/sandbox.sh "$ID" -- bash -c 'cd /work/pre/cadna_f-0.6.5/examples && ./ex3' > "$E/run.log" 2>&1
python3 -I - "$E/run.log" <<'PY'
import re, sys
s = open(sys.argv[1], encoding="utf-8").read()
m = re.search(r"Determinant\s*=\s*([0-9.]+D[+-]\d+)", s)
if not m:
    raise SystemExit("authors' ex3 output has no determinant")
v = float(m.group(1).replace("D", "E"))
print(f"VALUE Hilbert size-11 determinant, IEEE double, no pivoting {v:.16e}")
PY
