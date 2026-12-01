#!/usr/bin/env bash
set -euo pipefail
id=beu1983-prswfn-acey
scratch=/mnt/mishe-scratch/reproducibility-tail/$id
url=https://elsevier.digitalcommonsdata.com/public-files/datasets/g5g4c8vytn/files/89d13203-ec43-4c5d-a0a1-97469343d420/file_downloaded
archive_sha=bd8fe5c7470bd87dcbdc6a0f3e21dbfc47b0434c9ff07149d8076dc565a554be
rm -rf "$scratch"
tools/sandbox.sh --fetch "$id" -- bash -lc '
  set -e
  mkdir -p /work/bin /work/source
  curl -fL --retry 2 https://micro.mamba.pm/api/micromamba/linux-64/latest | tar -xj -C /work/bin --strip-components=1 bin/micromamba
  /work/bin/micromamba create -y -p /work/env -c conda-forge "gfortran_linux-64=16.2.0=hf502a2e_4"
  curl -fL --retry 2 https://elsevier.digitalcommonsdata.com/public-files/datasets/g5g4c8vytn/files/89d13203-ec43-4c5d-a0a1-97469343d420/file_downloaded -o /work/acey.gz
  echo "bd8fe5c7470bd87dcbdc6a0f3e21dbfc47b0434c9ff07149d8076dc565a554be  /work/acey.gz" | sha256sum -c -
  gzip -dc /work/acey.gz > /work/source/ACEY.f
  /work/bin/micromamba list -p /work/env --explicit
'
python3 tools/verify_sources.py manifest "$scratch/source" > "$scratch/manifest.pre"
tools/sandbox.sh "$id" -- bash -lc '
python3 - <<"PY"
from pathlib import Path
src = Path("/work/source/ACEY.f").read_text().splitlines()
out = []
for line in src[3:]:
    line = line[:72]
    if line.startswith("    Y1="):
        line = "  " + line
    line = line.replace("1.E 65", "1.E65")
    out.append(line)
Path("/work/source/PRSWFN.f").write_text("\n".join(out) + "\n")
PY
'
python3 tools/verify_sources.py manifest "$scratch/source" > "$scratch/manifest.mid"
tools/sandbox.sh beu1983-prswfn-acey -- bash -lc '/work/env/bin/x86_64-conda-linux-gnu-gfortran -std=legacy -ffixed-line-length-72 -fdefault-real-8 /work/source/PRSWFN.f -o /work/prswfn && /work/prswfn > /work/run.stdout 2> /work/run.stderr && cat /work/run.stdout && cat /work/run.stderr >&2 && /usr/bin/python3 -c "import sys; exec(bytes.fromhex(sys.argv[1]))" 696d706f72742072653b20743d6f70656e28222f776f726b2f72756e2e7374646f757422292e7265616428292e73706c69746c696e657328293b20726f773d6e657874287820666f72207820696e207420696620782e73706c697428295b3a335d3d3d5b2230222c2230222c22312e225d293b207072696e74282256414c5545205231286d3d302c6c3d302c633d312c78693d312e3030352920252e386622202520666c6f617428726f772e73706c697428295b335d2929'
python3 tools/verify_sources.py manifest "$scratch/source" > "$scratch/manifest.post"
