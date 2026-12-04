#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
id=marbac-biernacki-vandewalle2014-clustericat-dentistry-bic

# Fetch the authors' archive and create a pinned R toolchain inside the sandbox.
tools/sandbox.sh --fetch "$id" -- bash -lc '
  set -euo pipefail
  curl -fL --connect-timeout 20 --max-time 180 https://download.r-forge.r-project.org/src/contrib/Clustericat_0.5.tar.gz -o /work/Clustericat_0.5.tar.gz
  printf "%s  %s\n" 3a402c468cea735554aa87aa5e8196176fea1f7a0490b4c92daa080831e564a9 /work/Clustericat_0.5.tar.gz | sha256sum -c -
  curl -fL --connect-timeout 20 --max-time 180 https://micro.mamba.pm/api/micromamba/linux-64/latest -o /work/micromamba.tar.bz2
  printf "%s  %s\n" 9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b /work/micromamba.tar.bz2 | sha256sum -c -
  tar -xjf /work/micromamba.tar.bz2 -C /work bin/micromamba
  mkdir -p /work/rlib
  /work/bin/micromamba create -y -p /work/r-env -c conda-forge r-base=4.3.3 r-rcpp=1.0.10 cxx-compiler=2.0.0 gcc=15.3.0 gxx=15.3.0
  /work/bin/micromamba run -p /work/r-env R CMD INSTALL --library=/work/rlib /work/Clustericat_0.5.tar.gz
'

# Run the paper's Table 3 settings in the isolated, network-disabled sandbox.
tools/sandbox.sh "$id" -- bash -lc '
  set -euo pipefail
  /work/bin/micromamba run -p /work/r-env Rscript --vanilla -e "set.seed(1); .libPaths(c(\"/work/rlib\", .libPaths())); library(Clustericat); data(\"dentist\"); st <- strategycat(dentist, nb_init=20, stop_criterion=500); res <- clustercat(dentist, nb_cluster=2, modal=rep(2,5), strategy=st); lines <- capture.output(print(summary(res))); hit <- grep(\"Number of classes: 2.*BIC value:\", lines, value=TRUE); value <- strsplit(sub(\".*BIC value: *\", \"\", hit), \" \")[[1]][1]; cat(\"VALUE ccm_dentistry_bic_at_g2 \", value, \"\\n\", sep=\"\")"
'
