#!/usr/bin/env bash
# Canonical clean rerun of Robinson (2014), Section 2, using the authors' broom 0.3.4.
set -euo pipefail
ID=robinson2014-broom-tidy-lm
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
W="/mnt/mishe-scratch/reproducibility-tail/$ID"
LOG="${LOG:-$here/evidence/recipe-run.log}"
mkdir -p "$(dirname "$LOG")"
rm -rf "$W"
mkdir -p "$W"
cp "$here/impl/run.R" "$W/run.R"
cp "$here/evidence/conda-lock.txt" "$W/conda-lock.txt"
cd "$root"
exec > >(tee "$LOG") 2>&1
PAPER_SHA=af11bfbf29aab3a987c7d4b0c3350678d4f1dc9d6bde35397c7def94bf015460
BROOM_SHA=3122dd8a24b9feadf88d30b78c75e372a6fc9eadec10e6a9593c046a5e985b8f
MM=https://micro.mamba.pm/api/micromamba/linux-64/2.10.0
PAPER=https://github.com/dgrtwo/broom_paper/archive/39ddd9ad70e9a10b9a3904950d6358a367d9f327.tar.gz
BROOM=https://github.com/tidymodels/broom/archive/9b521e1cd60f4ad11853c1d19244e23efe75b0f2.tar.gz

echo '== fetch pinned paper source, broom source, and micromamba'
SANDBOX_WALL_SECONDS=120 tools/sandbox.sh --fetch "$ID" -- sh -c "curl -fsSL -o /work/broom-paper.tar.gz '$PAPER' && curl -fsSL -o /work/broom-0.3.4.tar.gz '$BROOM' && curl -fsSL -o /work/mm.tar.bz2 '$MM' && mkdir -p /work/mm && tar -xjf /work/mm.tar.bz2 -C /work/mm bin/micromamba && sha256sum /work/broom-paper.tar.gz /work/broom-0.3.4.tar.gz"
tools/sandbox.sh "$ID" -- sh -c "echo '$PAPER_SHA  /work/broom-paper.tar.gz' | sha256sum -c - && echo '$BROOM_SHA  /work/broom-0.3.4.tar.gz' | sha256sum -c -"
echo '== install the exact recorded conda package set'
SANDBOX_WALL_SECONDS=240 tools/sandbox.sh --fetch "$ID" -- sh -c 'MAMBA_ROOT_PREFIX=/work/mamba /work/mm/bin/micromamba create -y -q -p /work/r --file /work/conda-lock.txt'
echo '== unpack and install the authors’ unchanged broom source'
tools/sandbox.sh "$ID" -- sh -c 'set -e; mkdir -p /work/paper /work/broom /work/Rlib; tar -xzf /work/broom-paper.tar.gz -C /work/paper; tar -xzf /work/broom-0.3.4.tar.gz -C /work/broom; export PATH=/work/r/bin:$PATH; R CMD INSTALL -l /work/Rlib /work/broom/broom-9b521e1cd60f4ad11853c1d19244e23efe75b0f2'
echo '== authors’ Section 2 example, twice in independent Rscript processes'
tools/sandbox.sh "$ID" -- sh -c 'set -e; export PATH=/work/r/bin:$PATH R_LIBS=/work/Rlib:/work/r/lib/R/library; Rscript --vanilla /work/run.R; Rscript --vanilla /work/run.R'
VALUE=$(grep '^VALUE wt_coefficient_estimate ' "$LOG" | tail -1 | awk '{print $3}')
test -n "$VALUE"
echo "VALUE wt_coefficient_estimate $VALUE"
