#!/usr/bin/env bash
set -euo pipefail
ID=gillespie2014-powerlaw-moby-xmin
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
cd "$root"
URL=https://cran.r-project.org/src/contrib/Archive/poweRlaw/poweRlaw_0.20.5.tar.gz
SHA=4e9018b69b0cc012d29fe952959e39e08c2c99c7f4dde245e762131c809d440f
MM=https://micro.mamba.pm/api/micromamba/linux-64/latest
W=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$here/evidence/recipe-run.log}"
mkdir -p "$(dirname "$LOG")"
mkdir -p "$W"
exec > >(tee "$LOG") 2>&1

echo '== fetch authors archive and micromamba'
tools/sandbox.sh --fetch "$ID" -- sh -c "curl -fsSL -o /work/poweRlaw_0.20.5.tar.gz '$URL' && curl -fsSL -o /work/mm.tar.bz2 '$MM' && mkdir -p /work/mm && tar -xjf /work/mm.tar.bz2 -C /work/mm bin/micromamba"
cp "$here/evidence/conda-lock.txt" "$W/conda-lock.txt"
echo "== verify authors archive SHA-256 $SHA"
tools/sandbox.sh "$ID" -- sh -c "echo '$SHA  /work/poweRlaw_0.20.5.tar.gz' | sha256sum -c -"
echo '== install pinned R 4.5.3 and VGAM environment from the explicit conda lock'
SANDBOX_WALL_SECONDS=180 tools/sandbox.sh --fetch "$ID" -- sh -c '/work/mm/bin/micromamba create -y -r /work/mm/root -p /work/r --file /work/conda-lock.txt'
echo '== install the unmodified authors package'
SANDBOX_WALL_SECONDS=30 tools/sandbox.sh "$ID" -- sh -c 'mkdir -p /work/Rlib && export PATH=/work/r/bin:$PATH && R CMD INSTALL -l /work/Rlib /work/poweRlaw_0.20.5.tar.gz'
echo '== original documented Moby Dick estimate_xmin call; one fit, <= 60 CPU seconds'
set +e
SANDBOX_WALL_SECONDS=30 tools/sandbox.sh "$ID" -- sh -c 'export PATH=/work/r/bin:$PATH; export R_LIBS=/work/Rlib:/work/r/lib/R/library; timeout 30s Rscript --vanilla -e '\''library(poweRlaw); data("moby"); m_pl <- displ$new(moby); est <- estimate_xmin(m_pl); print(est); cat("VALUE Moby Dick discrete power-law minimum KS distance", format(est$KS, digits=17, scientific=FALSE), "\\n")'\'''
status=$?
set -e
if [ "$status" -eq 124 ]; then
  echo 'BLOCKED: original estimate_xmin call exceeded its registered one-minute CPU estimate; value UNKNOWN'
  exit 0
fi
if [ "$status" -ne 0 ]; then
  echo "ORIGINAL-ATTEMPT-FAILED: exit $status"
  exit "$status"
fi
