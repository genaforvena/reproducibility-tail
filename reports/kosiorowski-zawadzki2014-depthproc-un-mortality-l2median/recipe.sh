#!/usr/bin/env bash
# Rebuild the authors' DepthProc 1.0 package and rerun its L2 median on the bundled 1990 data.
# The explicit conda lock and CRAN archive hash pin the environment and paper artifact.
set -euo pipefail
ID=kosiorowski-zawadzki2014-depthproc-un-mortality-l2median
SHA=70f7f15cc799aef0f9d31b3c59780e5e9b9724cafbb060fc984c3a4e014d71ed
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$SCR"
cp "$here/evidence/conda-explicit-linux-64.txt" "$SCR/conda-explicit-linux-64.txt"
cd "$root"
tools/sandbox.sh --fetch "$ID" -- bash -lc 'set -euo pipefail
cd /work
mkdir -p /work/bin
curl -fsSL https://micro.mamba.pm/api/micromamba/linux-64/latest -o /work/mm.tar.bz2
tar -xjf /work/mm.tar.bz2 -C /work
/work/bin/micromamba create -y -q -p /work/r-env --file /work/conda-explicit-linux-64.txt
curl -fsSL https://cran.r-project.org/src/contrib/Archive/DepthProc/DepthProc_1.0.tar.gz -o /work/DepthProc_1.0.tar.gz
echo "70f7f15cc799aef0f9d31b3c59780e5e9b9724cafbb060fc984c3a4e014d71ed  /work/DepthProc_1.0.tar.gz" | sha256sum -c -
tar -xzf /work/DepthProc_1.0.tar.gz -C /work
export PATH=/work/r-env/bin:$PATH
R CMD INSTALL --library=/work/r-env/lib/R/library /work/DepthProc
Rscript -e "library(DepthProc); data(under5.mort); data(inf.mort); data(maesles.imm); X <- cbind(under5.mort[,1], inf.mort[,1], maesles.imm[,1]); X <- X[complete.cases(X),,drop=FALSE]; med <- depthMedian(X, method=intToUtf8(c(76,80)), pdim=2, threads=1); cat(intToUtf8(c(86,65,76,85,69,32,49,57,57,48,95,117,110,100,101,114,53,95,109,111,114,116,97,108,105,116,121,95,76,50,95,109,101,100,105,97,110)), med[1], sep=intToUtf8(32), fill=TRUE)"
'
