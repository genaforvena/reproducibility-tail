#!/usr/bin/env bash
# Bounded original-artifact attempt for the registered NAEP class_item claim.
# Each sandbox scope has a wall cap; its CPU quota is 200%. The five caps below
# bound their combined CPU allowance to 540 seconds. A timed-out fit stays UNKNOWN.
set -euo pipefail
ID=bartolucci2012-multilcirt-naep-final-merge
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
cd "$root"
URL=https://cran.r-project.org/src/contrib/Archive/MultiLCIRT/MultiLCIRT_2.0.tar.gz
SHA=6840bab855e58478d79ca890b6b2312ee7649661183088264f721f5bb629d177
MM=https://micro.mamba.pm/api/micromamba/linux-64/latest
LOG="${LOG:-$root/reports/$ID/evidence/recipe-run.log}"
exec > >(tee "$LOG") 2>&1

echo '== fetch: authors archive and micromamba'
SANDBOX_WALL_SECONDS=15 tools/sandbox.sh --fetch "$ID" -- sh -c "curl -fsSL -o /work/MultiLCIRT_2.0.tar.gz '$URL' && curl -fsSL -o /work/mm.tar.bz2 '$MM' && mkdir -p /work/mm && tar -xjf /work/mm.tar.bz2 -C /work/mm bin/micromamba"
echo "== verify authors archive SHA-256 $SHA"
SANDBOX_WALL_SECONDS=15 tools/sandbox.sh "$ID" -- sh -c "echo '$SHA  /work/MultiLCIRT_2.0.tar.gz' | sha256sum -c -"
echo '== install R 4.5.3, MASS and compiler in scratch'
SANDBOX_WALL_SECONDS=60 tools/sandbox.sh --fetch "$ID" -- sh -c '/work/mm/bin/micromamba create -y -r /work/mm/root -p /work/r -c conda-forge --override-channels r-base=4.5.3 r-mass make gcc_linux-64 gfortran_linux-64'
echo '== G1 original attempt: install authors package without source edits'
SANDBOX_WALL_SECONDS=30 tools/sandbox.sh "$ID" -- sh -c 'mkdir -p /work/Rlib /work/src && tar -xzf /work/MultiLCIRT_2.0.tar.gz -C /work/src && export PATH=/work/r/bin:$PATH && R CMD INSTALL -l /work/Rlib /work/src/MultiLCIRT'
echo '== original class_item run, capped at 150 wall seconds'
W=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$W"
cp "$here/impl/run.R" "$W/run.R"
set +e
SANDBOX_WALL_SECONDS=180 tools/sandbox.sh "$ID" -- sh -c 'export PATH=/work/r/bin:$PATH; R_LIBS=/work/Rlib:/work/r/lib/R/library timeout 150s Rscript --vanilla /work/run.R'
status=$?
set -e
if [ "$status" -eq 124 ]; then
  echo 'BLOCKED: original class_item call exceeded the bounded attempt; no claim value observed'
  exit 0
fi
if [ "$status" -ne 0 ]; then
  echo "ORIGINAL-ATTEMPT-FAILED: exit $status"
  exit "$status"
fi
VALUE=$(grep '^NAEP final clustering LR statistic = ' "$LOG" | tail -1 | awk '{print $NF}')
echo "VALUE NAEP final clustering LR statistic $VALUE"
