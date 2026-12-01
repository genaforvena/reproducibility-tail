#!/usr/bin/env bash
# Rebuild the authors' unchanged TOMS 796 sources and run their full sample driver.
set -euo pipefail
ID=damore1999-invltf-796
URL=https://www.netlib.org/toms/796.gz
SHA=1bb8b3c551d121ab7e64236e2ec2f1cb431ce059cfb8ce63887ca1a5668ca61c
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
cd "$root"
rm -rf "$SCR"

# Fetch only the registered archive and pinned compiler into sandbox scratch.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail
cd /work
curl -fL --retry 2 -o 796.gz '$URL'
echo '$SHA  796.gz' | sha256sum -c -
gunzip -c 796.gz > 796.shar
curl -fLs --retry 2 https://micro.mamba.pm/api/micromamba/linux-64/latest -o micromamba.tar.bz2
tar -xjf micromamba.tar.bz2 -C /work bin/micromamba
/work/bin/micromamba --version > micromamba-version.txt
/work/bin/micromamba create -y -q -p /work/env -c conda-forge 'gfortran_linux-64=16.2.0' > compiler-install.txt 2>&1
/work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran --version | head -n 1 > toolchain-version.txt
"

# Run the archive's extraction script only inside the sandbox.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; cd /work; mkdir -p source; python3 -c "p=\"796.shar\"; s=open(p).read(); open(\"extract.sh\",\"w\").write(s[s.index(\"#! /bin/sh\"):])"; cd source; /bin/sh ../extract.sh > /work/extract.log 2>&1'

# Source manifests bracket the build-only compiler compatibility flag.
python3 tools/verify_sources.py manifest "$SCR/source" > "$SCR/manifest.pre"
python3 tools/verify_sources.py manifest "$SCR/source" > "$SCR/manifest.mid"
tools/sandbox.sh damore1999-invltf-796 -- bash -lc 'set -euo pipefail; cd /work/source; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -fno-automatic -o main main.f invltf.f d1mach.f database.f; /work/bin/micromamba run -p /work/env ./main > /work/run-output.txt'
python3 tools/verify_sources.py manifest "$SCR/source" > "$SCR/manifest.post"

# Record the build-only proof, then retain the reproducible inputs and output.
python3 - <<'PY'
import subprocess
cmd = "tools/sandbox.sh damore1999-invltf-796 -- bash -lc 'set -euo pipefail; cd /work/source; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -fno-automatic -o main main.f invltf.f d1mach.f database.f; /work/bin/micromamba run -p /work/env ./main > /work/run-output.txt'"
subprocess.run([
    "python3", "tools/verify_sources.py", "record", "--repo", ".", "--id", "damore1999-invltf-796",
    "--pre", "/mnt/mishe-scratch/reproducibility-tail/damore1999-invltf-796/manifest.pre",
    "--mid", "/mnt/mishe-scratch/reproducibility-tail/damore1999-invltf-796/manifest.mid",
    "--post", "/mnt/mishe-scratch/reproducibility-tail/damore1999-invltf-796/manifest.post",
    "--command", cmd,
], check=True)
PY
cp "$SCR/796.gz" "$here/evidence/796.gz"
cp "$SCR/source/res" "$here/evidence/reference-res.txt"
cp "$SCR/run-output.txt" "$here/evidence/recipe-output.txt"
cp "$SCR/compiler-install.txt" "$here/evidence/compiler-install.txt"
cp "$SCR/toolchain-version.txt" "$here/evidence/toolchain-version.txt"
cp "$SCR/micromamba-version.txt" "$here/evidence/micromamba-version.txt"
python3 - "$SCR/run-output.txt" <<'PY'
import pathlib, re, sys
text = pathlib.Path(sys.argv[1]).read_text()
match = re.search(r"TEST FUNCTION ----->\s+4(.*?)(?=TEST FUNCTION ----->|\Z)", text, re.S)
if not match:
    raise SystemExit("test function 4 output section is missing")
rows = [line for line in match.group(1).splitlines() if re.match(r"\s*12\.0\s", line)]
if len(rows) != 1:
    raise SystemExit(f"expected exactly one t=12.0 row in test function 4, found {len(rows)}")
print("VALUE FCAL test function 4, t=12.0 (shipped res) " + rows[0].split()[1])
PY
