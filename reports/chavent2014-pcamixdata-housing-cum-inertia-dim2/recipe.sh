#!/usr/bin/env bash
# Rebuild the authors' PCAmixdata 3.1 package and run its shipped housing vignette twice.
set -euo pipefail
ID=chavent2014-pcamixdata-housing-cum-inertia-dim2
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
W="/mnt/mishe-scratch/reproducibility-tail/$ID"
LOG="${LOG:-$here/evidence/recipe-run.log}"
URL=https://cran.r-project.org/src/contrib/PCAmixdata_3.1.tar.gz
SHA=70d79c479ce86e6541c8c17e5d8cd0f8129beef4788f376b336072c896d5993a
MM=https://micro.mamba.pm/api/micromamba/linux-64/2.10.0

rm -rf "$W"
mkdir -p "$W" "$(dirname "$LOG")"
cd "$root"
exec > >(tee "$LOG") 2>&1
cp "$here/evidence/conda-explicit.txt" "$W/conda-explicit.txt"

echo '== fetch the registered authors\x27 source archive and pinned micromamba'
tools/sandbox.sh --fetch "$ID" -- bash -lc "curl -fLsS '$URL' -o /work/PCAmixdata_3.1.tar.gz && echo '$SHA  /work/PCAmixdata_3.1.tar.gz' | sha256sum -c - && curl -fLsS '$MM' -o /work/mm.tar.bz2 && mkdir -p /work/mm && tar -xjf /work/mm.tar.bz2 -C /work/mm bin/micromamba && test \"\$(/work/mm/bin/micromamba --version)\" = 2.10.0"

echo '== restore the pinned R environment'
tools/sandbox.sh --fetch "$ID" -- bash -lc 'set -euo pipefail; tail -n +3 /work/conda-explicit.txt > /work/conda-lock.txt; MAMBA_ROOT_PREFIX=/work/mm/root /work/mm/bin/micromamba create -y -q -p /work/r --file /work/conda-lock.txt'

echo '== install the unmodified archive and run its shipped vignette twice'
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; mkdir -p /work/pkg /work/Rlib; tar -xzf /work/PCAmixdata_3.1.tar.gz -C /work/pkg; export PATH=/work/r/bin:$PATH R_LIBS=/work/Rlib; R CMD INSTALL -l /work/Rlib /work/pkg/PCAmixdata; Rscript --vanilla /work/pkg/PCAmixdata/inst/doc/PCAmixdata.R > /work/run1.txt; Rscript --vanilla /work/pkg/PCAmixdata/inst/doc/PCAmixdata.R > /work/run2.txt; extract() { awk '\''/Eigenvalue[[:space:]]+Proportion[[:space:]]+Cumulative/ {table=1; next} table && $1=="dim" && $2=="2" {print $5; exit}'\'' "$1"; }; V1=$(extract /work/run1.txt); V2=$(extract /work/run2.txt); test -n "$V1" && test "$V1" = "$V2"; printf "VALUE housing_cumulative_inertia_dim2_percent %s\\n" "$V2"'
