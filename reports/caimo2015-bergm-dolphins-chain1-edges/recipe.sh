#!/usr/bin/env bash
# Fetch dependencies in a network-enabled sandbox, then run the authors' code offline.
# The authors' data URL timed out in the original attempt; Newman is the documented
# canonical graph source but has not been byte-compared with UCI's file.
set -euo pipefail
ID=caimo2015-bergm-dolphins-chain1-edges
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
BERGM_SHA=82c279e7395d3e4213874e8c9752fbf707b7ba476f09541bb75623f7d4c5fdd9
ERGM_SHA=a693547c61aa687cce76694a0e97af5a19812ddfc2a152e320c46dbee13ed6d7
DATA_SHA=42ad752c1711f2e9ab625aef0fb123463523a2590825b546b02ecac23735aa4c
mkdir -p "$E"
exec > >(tee "$E/recipe-run.log") 2>&1
cd "$root"
rm -rf "$SCR"
mkdir -p "$SCR"
cp "$E/environment-explicit.txt" "$SCR/environment-explicit.txt"
cp "$here/impl/run.R" "$SCR/run.R"
cp "$here/impl/prepare_dolphins.py" "$SCR/prepare_dolphins.py"

echo '== fetch pinned artifacts and install the locked R environment (network enabled)'
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail
cd /work
curl -fsSL --retry 2 -o Bergm_3.0.1.tar.gz https://cran.r-project.org/src/contrib/Archive/Bergm/Bergm_3.0.1.tar.gz
echo '$BERGM_SHA  Bergm_3.0.1.tar.gz' | sha256sum -c -
curl -fsSL --retry 2 -o ergm_3.5.1.tar.gz https://cran.r-project.org/src/contrib/Archive/ergm/ergm_3.5.1.tar.gz
echo '$ERGM_SHA  ergm_3.5.1.tar.gz' | sha256sum -c -
curl -fsSL --retry 2 -o newman-dolphins.zip https://www-personal.umich.edu/~mejn/netdata/dolphins.zip
echo '$DATA_SHA  newman-dolphins.zip' | sha256sum -c -
curl -fsSL --retry 2 -o micromamba.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/2.10.0
tar -xjf micromamba.tar.bz2 -C /work bin/micromamba
/work/bin/micromamba --version > /work/micromamba-version.txt
/work/bin/micromamba create -y -q -p /work/r-env --file /work/environment-explicit.txt
/work/bin/micromamba run -p /work/r-env R CMD INSTALL --library=/work/r-env/lib/R/library /work/ergm_3.5.1.tar.gz > /work/ergm-install.log 2>&1
/work/bin/micromamba run -p /work/r-env R CMD INSTALL --library=/work/r-env/lib/R/library /work/Bergm_3.0.1.tar.gz > /work/Bergm-install.log 2>&1
/work/bin/micromamba list -p /work/r-env --explicit > /work/resolved-explicit.txt
"

echo '== convert the pinned data and run the registered code (network disabled)'
tools/sandbox.sh "$ID" -- bash -lc "set -euo pipefail
cd /work
mkdir -p newman
unzip -q newman-dolphins.zip -d newman
GML=\$(find /work/newman -type f -name dolphins.gml -print -quit)
test -n \"\$GML\"
python3 -I /work/prepare_dolphins.py \"\$GML\" /work/dolphins-edges.tsv
/work/bin/micromamba run -p /work/r-env Rscript -e 'for (p in c(\"Bergm\", \"ergm\", \"network\", \"coda\", \"mvtnorm\", \"lpSolve\")) cat(p, as.character(packageVersion(p)), \"\\n\")' > /work/environment-versions.txt
MAIN_ITERS=1200 AUX_ITERS=3000 /work/bin/micromamba run -p /work/r-env Rscript /work/run.R > /work/full-run.log 2>&1
cat /work/full-run.log
"

for f in Bergm_3.0.1.tar.gz ergm_3.5.1.tar.gz newman-dolphins.zip micromamba-version.txt ergm-install.log Bergm-install.log resolved-explicit.txt environment-versions.txt full-run.log dolphins-edges.tsv; do
  cp "$SCR/$f" "$E/$f"
done
sha256sum "$E/Bergm_3.0.1.tar.gz" "$E/ergm_3.5.1.tar.gz" "$E/newman-dolphins.zip" > "$E/archive-sha256.txt"
echo '== registered claim output is in full-run.log above'
