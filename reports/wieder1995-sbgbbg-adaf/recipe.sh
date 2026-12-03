#!/usr/bin/env bash
# Rebuild SBGBBG from the authors' published Mendeley Data v1 archive and rerun
# the registered Cu-film principal-stress claim. The combined archive is unpacked
# in the sandbox; its README and data are not compilable source as delivered.
set -euo pipefail
ID=wieder1995-sbgbbg-adaf
URL=https://data.mendeley.com/public-api/zip/7cwvnn3mw7/download/1
ZIP_SHA=4d729ebf43e643d7b3d28618534fff0e02e6bd20b7fb9556377797526650df3f
SOURCE_SHA=22b5ea5194d3bc730d9071efd81e7d1cf64e90cf2d541f895d1fd2d7d3927a7e
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E"
cd "$root"

# Download only the published code/data archive and install the pinned compiler
# inside the fetch-enabled sandbox.
tools/sandbox.sh --fetch "$ID" -- bash -s <<'FETCH'
set -euo pipefail
rm -rf /work/dataset /work/adaf_v1_0.zip /work/adaf_v1_0.txt
curl -fL --connect-timeout 20 --max-time 120 -o /work/adaf_v1_0.zip https://data.mendeley.com/public-api/zip/7cwvnn3mw7/download/1
echo '4d729ebf43e643d7b3d28618534fff0e02e6bd20b7fb9556377797526650df3f  /work/adaf_v1_0.zip' | sha256sum -c -
unzip -q /work/adaf_v1_0.zip -d /work/dataset
gzip -dc /work/dataset/*/adaf_v1_0.gz > /work/adaf_v1_0.txt
test -x /work/bin/micromamba || { curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; tar -xjf /work/mm.tar.bz2 -C /work bin/micromamba; }
test -x /work/env16/bin/gfortran || /work/bin/micromamba create -y -q -p /work/env16 -r /work/mamba -c conda-forge gfortran=16.2.0 make
/work/bin/micromamba --version > /work/micromamba-version.txt
/work/env16/bin/gfortran --version | head -1 > /work/gfortran-version.txt
FETCH

# Strip the CPC record's eight-character line labels and separate the documented
# contiguous source and the two example data files inside the sandbox. No source
# statement is edited; the archive's README directs removal of percent comments.
tools/sandbox.sh "$ID" -- bash -s <<'RUN'
set -euo pipefail
export PATH=/work/env16/bin:$PATH
rm -rf /work/recovered /work/run-O2 /work/run-O0
mkdir -p /work/recovered
sed -n '41,8046p' /work/adaf_v1_0.txt | cut -c1-72 > /work/recovered/sbgbbg.for
actual_source_sha=$(sha256sum /work/recovered/sbgbbg.for | cut -d' ' -f1)
test "$actual_source_sha" = '22b5ea5194d3bc730d9071efd81e7d1cf64e90cf2d541f895d1fd2d7d3927a7e'
sed -n '8056,8227p' /work/adaf_v1_0.txt | awk '!/^[[:space:]]*%/ {sub(/%.*/, ""); print}' > /work/recovered/cgpt1-4.gen
sed -n '8231,8254p' /work/adaf_v1_0.txt | awk '!/^[[:space:]]*%/ {sub(/%.*/, ""); print}' > /work/recovered/copper.sta
value_o2=
value_o0=
for spec in O2:-O2 O0:-O0; do
  opt=${spec%%:*}
  flag=${spec#*:}
  build=/work/build-$opt
  run=/work/run-$opt
  mkdir -p "$build" "$run"
  gfortran -ffixed-form "$flag" -std=legacy -fallow-argument-mismatch /work/recovered/sbgbbg.for -o "$build/sbgbbg" > "$build/build.log" 2>&1
  cp /work/recovered/cgpt1-4.gen /work/recovered/copper.sta "$run/"
  cd "$run"
  printf '2\n2\n0\ncgpt1-4.gen\ncopper.sta\n3\n1\n1\n1\n2\n2\n5\n' > input.txt
  timeout 60s "$build/sbgbbg" < input.txt > stdout.txt 2>stderr.txt
  value=$(awk '/S\(1,1\) \+\- DELTA S\(1,1\)/ {print $6; exit}' phipsi.out)
  test -n "$value"
  printf 'PASS %s principal_stress_S11 %s\n' "$opt" "$value"
  if [ "$opt" = O2 ]; then value_o2=$value; else value_o0=$value; fi
  cd /work
 done
test "$value_o2" = "$value_o0"
printf 'VALUE principal_stress_S11 %s\n' "$value_o2"
RUN

cp "$SCR/micromamba-version.txt" "$E/"
cp "$SCR/gfortran-version.txt" "$E/"
cp "$SCR/run-O2/phipsi.out" "$E/pass1-o2-phipsi.out"
cp "$SCR/run-O0/phipsi.out" "$E/pass2-o0-phipsi.out"
