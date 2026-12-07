#!/usr/bin/env bash
# Fetch and run the registered authors' clustvarsel 2.0 package in a pinned R environment.
set -euo pipefail
ID=scrucca2014-clustvarsel-crabs-bic
URL=https://cran.r-project.org/src/contrib/Archive/clustvarsel/clustvarsel_2.0.tar.gz
SHA=35f0e5d2cc3b5c298195b8212aa40ac74c2ae2e5c8b48e885dd571ac44468962
MM=https://micro.mamba.pm/api/micromamba/linux-64/2.10.0
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
mkdir -p "$E"
cd "$root"

tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail
  rm -rf /work/r-env /work/clustvarsel_2.0.tar.gz
  curl -fLsS '$URL' -o /work/clustvarsel_2.0.tar.gz
  echo '$SHA  /work/clustvarsel_2.0.tar.gz' | sha256sum -c -
  mkdir -p /work/bin
  curl -fLsS '$MM' | tar -xj -C /work/bin --strip-components=1 bin/micromamba
  test \"\$(/work/bin/micromamba --version)\" = 2.10.0
  /work/bin/micromamba create -y -p /work/r-env -c conda-forge 'r-base=4.4.3' 'r-mclust=6.1.1' 'r-mass=7.3_64' 'r-bma=3.18.20' 'r-foreach=1.5.2' 'r-iterators=1.0.14'
" > "$E/environment-install.log" 2>&1

# Install and invoke the unmodified authors' package; preserve its complete output.
tools/sandbox.sh "$ID" -- bash -lc '/work/bin/micromamba run -p /work/r-env R CMD INSTALL /work/clustvarsel_2.0.tar.gz && /work/bin/micromamba run -p /work/r-env Rscript -e '\''library(MASS); library(clustvarsel); data(crabs); X <- crabs[, c("CW", "RW", "FL", "BD")]; fit <- clustvarsel(X, G=1:5, direction="forward"); print(fit); cat("VALUE crabs_four_feature_clustering_bic", format(fit$steps.info$BIC[5], digits=17, scientific=FALSE), "\\n"); cat("PACKAGE_VERSION", as.character(packageVersion("clustvarsel")), "\\n")'\''' > "$E/patched-attempt.log" 2>&1
grep '^VALUE ' "$E/patched-attempt.log"
