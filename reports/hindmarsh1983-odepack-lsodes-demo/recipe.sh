#!/usr/bin/env bash
# Fetch and build the authors' DLSODES example, extracting its verbatim source block.
set -euo pipefail
ID=hindmarsh1983-odepack-lsodes-demo
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/../.." && pwd)"
cd "$repo"
E="$here/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E"
rm -rf "$SCR"

echo '== fetch pinned Netlib sources and isolated Fortran compiler'
tools/sandbox.sh --fetch "$ID" -- sh -c 'set -eu; cd /work; mkdir -p bin; \
  curl -fsSL -o opkddemos https://netlib.org/odepack/opkddemos; \
  curl -fsSL -o opkdmain.f https://netlib.org/odepack/opkdmain.f; \
  curl -fsSL -o opkda1.f https://netlib.org/odepack/opkda1.f; \
  curl -fsSL -o opkda2.f https://netlib.org/odepack/opkda2.f; \
  test "$(sha256sum opkddemos | cut -d" " -f1)" = e545f949188bf3a3693acecad3f62a7e8c5476557315b6309113ef815299042a; \
  curl -fsSL -o mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; \
  tar -xjf mm.tar.bz2 -C bin --strip-components=1 bin/micromamba; \
  test "$(./bin/micromamba --version)" = 2.10.0; \
  MAMBA_ROOT_PREFIX=/work/mamba ./bin/micromamba create -y -q -p /work/fortran -c conda-forge gfortran_linux-64=16.2.0; \
  ./bin/micromamba list -p /work/fortran > environment.txt; \
  /work/fortran/bin/x86_64-conda-linux-gnu-gfortran --version > compiler.txt; \
  sha256sum opkddemos opkdmain.f opkda1.f opkda2.f > sources.sha256'
cp "$SCR"/{opkddemos,opkdmain.f,opkda1.f,opkda2.f,sources.sha256,environment.txt,compiler.txt} "$E/"

python3 tools/verify_sources.py manifest "$SCR" > "$SCR/manifest.pre"

echo '== G1 original attempt: compile the complete combined source and sample-output file'
tools/sandbox.sh "$ID" -- sh -c 'set +e; cd /work; LD_LIBRARY_PATH=/work/fortran/lib /work/fortran/bin/x86_64-conda-linux-gnu-gfortran -ffixed-line-length-none -O2 opkddemos opkdmain.f opkda1.f opkda2.f -o original-demo > original-attempt.full.log 2>&1; rc=$?; echo "$rc" > original-attempt.exit; exit 0'
cp "$SCR/original-attempt.full.log" "$E/original-attempt.log"
printf 'EXIT=%s\n' "$(cat "$SCR/original-attempt.exit")" > "$E/original-attempt.status"

# Verbatim extraction of the DLSODES program in the authors' combined source/output file.
tools/sandbox.sh "$ID" -- sh -c 'set -eu; cd /work; sed -n "614,856p" opkddemos > dlsodes-demo.f'
python3 tools/verify_sources.py manifest "$SCR" > "$SCR/manifest.mid"

echo '== compile the extracted authors’ driver with ODEPACK sources and run it'
tools/sandbox.sh "$ID" -- sh -c 'set -eu; cd /work; LD_LIBRARY_PATH=/work/fortran/lib /work/fortran/bin/x86_64-conda-linux-gnu-gfortran -ffixed-line-length-none -std=legacy -O2 dlsodes-demo.f opkdmain.f opkda1.f opkda2.f -o dlsodes-demo; timeout 300 ./dlsodes-demo > output.txt; cat output.txt' > "$E/run.log"
cp "$SCR/output.txt" "$E/output.txt"
python3 tools/verify_sources.py manifest "$SCR" > "$SCR/manifest.post"
python3 tools/verify_sources.py record --repo . --id "$ID" --pre "$SCR/manifest.pre" --mid "$SCR/manifest.mid" --post "$SCR/manifest.post" --command '/work/fortran/bin/x86_64-conda-linux-gnu-gfortran -ffixed-line-length-none -std=legacy -O2 dlsodes-demo.f opkdmain.f opkda1.f opkda2.f -o dlsodes-demo' --archive-file "$SCR/opkddemos" --range 614:856 --extracted dlsodes-demo.f > "$E/patch-record.txt"
value="$(awk '/At t =  1.0/{getline; print $4; exit}' "$E/output.txt")"
test -n "$value"
value="${value//D/E}"
echo "VALUE DLSODES demo y(1) at t=1 $value"
