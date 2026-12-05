#!/usr/bin/env bash
set -euo pipefail
ID=iacus2015-cogarch-cp-b1-seed200
URL=https://cran.r-project.org/src/contrib/Archive/yuima/yuima_1.0.71.tar.gz
SHA=2e02e02fc2f80942d40ff40bc43217de34af36f5f1595a058f06d34de5410b2b
MM=https://micro.mamba.pm/api/micromamba/linux-64/2.10.0
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
scratch=/mnt/mishe-scratch/reproducibility-tail/$ID
cd "$root"
mkdir -p "$scratch"
cp "$here/evidence/environment-explicit.txt" "$scratch/environment-explicit.txt"

# Fetch the registered authors' source and rebuild the exact pinned R environment.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail
  curl -fLsS '$URL' -o /work/yuima_1.0.71.tar.gz
  echo '$SHA  /work/yuima_1.0.71.tar.gz' | sha256sum -c -
  mkdir -p /work/bin
  curl -fLsS '$MM' | tar -xj -C /work/bin --strip-components=1 bin/micromamba
  test \"\$(/work/bin/micromamba --version)\" = 2.10.0
  /work/bin/micromamba create -y -q -p /work/r-env -f /work/environment-explicit.txt
"

# Install and run the Section 6.1 code as printed in the paper. No network is available.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail
  /work/bin/micromamba run -p /work/r-env R CMD INSTALL /work/yuima_1.0.71.tar.gz > /work/install.log 2>&1
  /work/bin/micromamba run -p /work/r-env Rscript - > /work/run.log 2>&1 <<'"'"'RS'"'"'
library(yuima)
numSeed <- 200
param.cp <- list(a1=0.038, b1=0.053, a0=0.04/0.053, lambda=1, eta=0, sig2=1, x01=50.33)
mod.cp <- setCogarch(p=1, q=1, work=FALSE,
  measure=list(intensity="lambda", df=list("dnorm(z,eta,sig2)")), measure.type="CP",
  Cogarch.var="g", V.var="v", Latent.var="x", XinExpr=TRUE)
Term <- 1600
num <- 24000
set.seed(numSeed)
samp.cp <- setSampling(Terminal=Term, n=num)
sim.cp <- simulate(mod.cp, true.parameter=param.cp, sampling=samp.cp, method="euler")
res.cp <- gmm(sim.cp, start=param.cp, objFun="L2", Est.Incr="IncrPar")
summary(res.cp)
cat("VALUE COGARCH(1,1) compound-Poisson b1 estimate",
    format(coef(res.cp)["b1"], digits=12, scientific=TRUE), "\n")
RS
  grep -v "^VALUE " /work/run.log
  grep "^VALUE COGARCH(1,1) compound-Poisson b1 estimate " /work/run.log
'
