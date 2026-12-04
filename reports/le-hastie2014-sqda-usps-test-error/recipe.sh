#!/usr/bin/env bash
set -euo pipefail
ID=le-hastie2014-sqda-usps-test-error
HERE=$(cd "$(dirname "$0")" && pwd)
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$SCR"
cp "$HERE/impl/sqda_usps.R" "$SCR/sqda_usps.R"

# Only dependency and public-data retrieval runs with network, inside sandbox.
tools/sandbox.sh --fetch "$ID" -- bash -lc 'set -euo pipefail; cd /work
curl -fsSL -o JGL_2.3.2.tar.gz https://cran.r-project.org/src/contrib/Archive/JGL/JGL_2.3.2.tar.gz
curl -fsSL -o ElemStatLearn_2015.6.26.2.tar.gz https://cran.r-project.org/src/contrib/Archive/ElemStatLearn/ElemStatLearn_2015.6.26.2.tar.gz
curl -fsSL -o mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/2.10.0
echo "c2b7f32f19f4c2bdf4e3782ed2b727fc5ddc45681fd35605531376b581c85b7f  JGL_2.3.2.tar.gz" | sha256sum -c -
echo "a0f94a72f6188a0a5c855e3362b6b849bf7fd14efc2d824a8d2581f8bb1bd7fa  ElemStatLearn_2015.6.26.2.tar.gz" | sha256sum -c -
echo "9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b  mm.tar.bz2" | sha256sum -c -
tar -xjf mm.tar.bz2 -C . bin/micromamba
MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/Renv -c conda-forge r-base=4.3.3 r-igraph=2.1.4
mkdir -p /work/Rlib
/work/Renv/bin/R CMD INSTALL --library=/work/Rlib /work/JGL_2.3.2.tar.gz
/work/Renv/bin/R CMD INSTALL --library=/work/Rlib /work/ElemStatLearn_2015.6.26.2.tar.gz
R_LIBS=/work/Rlib /work/Renv/bin/Rscript /work/sqda_usps.R'
