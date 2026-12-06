#!/usr/bin/env bash
set -euo pipefail
id=fisher2014-interadapt-mistie-ad-power
scratch=/mnt/mishe-scratch/reproducibility-tail/$id
repo=$(cd "$(dirname "$0")/../.." && pwd)
rm -rf "$scratch"
mkdir -p "$scratch"
cp "$repo/reports/$id/evidence/environment.yml" "$scratch/environment.yml"

"$repo/tools/sandbox.sh" --fetch "$id" -- bash -c '
  set -e
  curl -fsSL -o /work/interAdapt_0.1.tar.gz https://cran.r-project.org/src/contrib/Archive/interAdapt/interAdapt_0.1.tar.gz
  echo "45cc4fb683c945177ca29b1365d16f08917cd533ca2453174dcde61aa819711a  /work/interAdapt_0.1.tar.gz" | sha256sum -c -
  curl -fsSL -o /work/micromamba.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest
  echo "9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b  /work/micromamba.tar.bz2" | sha256sum -c -
  mkdir -p /work/bin
  tar -xjf /work/micromamba.tar.bz2 -C /work bin/micromamba
  /work/bin/micromamba create -y -q -p /work/env -r /work/mamba -f /work/environment.yml
  tar -xzf /work/interAdapt_0.1.tar.gz -C /work
  /work/env/bin/R CMD INSTALL /work/interAdapt
'

"$repo/tools/sandbox.sh" "$id" -- /work/env/bin/Rscript -e 'library(interAdapt); set.seed(20261206); x<-compute_design_performance(lower_bound_treatment_effect_subpop_2=0, upper_bound_treatment_effect_subpop_2=0.125); tab<-x$performance_comparison[[1]]; ix<-which(abs(as.numeric(tab["Subpop.2 Tx. Effect",])-0.125)<1e-12); value<-as.numeric(tab["AD:Power H0C",ix])/100; cat("VALUE MISTIE adaptive design H0C power at 12.5% treatment effect in both subpopulations ",formatC(value,format="f",digits=4),"\n",sep="")'
