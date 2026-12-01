#!/usr/bin/env bash
# Rebuild and run the authors' CALGO 707 sample from the registered archive.
set -euo pipefail
ID=nardin1992-conhyp-707
SHA=246a64c3aae233bb87c784ce596156e848bd310823620829b8e69e53e4d99d39
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
cd "$root"
rm -rf "$SCR"

tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail
cd /work
curl -fL --retry 2 -o 707.gz https://www.netlib.org/toms/707.gz
echo '$SHA  707.gz' | sha256sum -c -
gunzip -c 707.gz > 707.txt
curl -fLs --retry 2 https://micro.mamba.pm/api/micromamba/linux-64/latest -o micromamba.tar.bz2
tar -xjf micromamba.tar.bz2 -C /work bin/micromamba
/work/bin/micromamba --version > micromamba-version.txt
/work/bin/micromamba create -y -q -p /work/env -c conda-forge 'gfortran_linux-64=16.2.0' > compiler-install.txt 2>&1
/work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran --version | head -n 1 > toolchain-version.txt
"

# The archive concatenates PROGRAM SAMPLE and its five-line DATA file.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail
cd /work
mkdir -p project
head -n 1004 707.txt > project/sample.f
tail -n 5 707.txt > project/DATA
cd project
set +e
/work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -o sample sample.f > /work/original-attempt.txt 2>&1
status=$?
echo "exit=$status" >> /work/original-attempt.txt
exit 0'

# The three manifests prove that only a compiler flag was needed; source bytes
# are unchanged before and after the authors' build.
python3 tools/verify_sources.py manifest "$SCR/project" > "$SCR/manifest.pre"
python3 tools/verify_sources.py manifest "$SCR/project" > "$SCR/manifest.mid"
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail
cd /work/project
/work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -fno-range-check -o sample sample.f > /work/compile.txt 2>&1'
python3 tools/verify_sources.py manifest "$SCR/project" > "$SCR/manifest.post"
python3 tools/verify_sources.py record --repo . --id "$ID" --pre "$SCR/manifest.pre" --mid "$SCR/manifest.mid" --post "$SCR/manifest.post" --command '/work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -fno-range-check -o sample sample.f'
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail
cd /work/project
./sample > /work/run-output.txt 2>&1'

mkdir -p "$here/evidence"
cp "$SCR/707.gz" "$here/evidence/707.gz"
cp "$SCR/707.txt" "$here/evidence/707.txt"
cp "$SCR/original-attempt.txt" "$here/evidence/original-attempt.txt"
cp "$SCR/compile.txt" "$here/evidence/compile.txt"
cp "$SCR/run-output.txt" "$here/evidence/run-output.txt"
cp "$SCR/compiler-install.txt" "$here/evidence/compiler-install.txt"
cp "$SCR/toolchain-version.txt" "$here/evidence/toolchain-version.txt"
cp "$SCR/micromamba-version.txt" "$here/evidence/micromamba-version.txt"
python3 - "$SCR/run-output.txt" <<'PY'
import pathlib, re, sys
text = pathlib.Path(sys.argv[1]).read_text()
matches = re.findall(r"RESULT FROM CONHYP=\s*(\S+)", text)
if len(matches) != 1:
    raise SystemExit(f"expected one CONHYP value, found {len(matches)}")
print("VALUE Re CONHYP(A=-15+55i, B=20+25i, Z=-100+200i, LNCHF=0, IP=10) " + matches[0].replace("D", "E").replace("d", "e"))
PY
