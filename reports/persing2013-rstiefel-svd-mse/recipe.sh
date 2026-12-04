#!/usr/bin/env bash
set -euo pipefail
ID=persing2013-rstiefel-svd-mse
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
LOG="${LOG:-$here/evidence/recipe-run.log}"
exec > >(tee "$LOG") 2>&1
W=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$W"
cp "$here/impl/published_example.R" "$W/published_example.R"
cp "$here/evidence/environment-linux-64.explicit" "$W/environment-linux-64.explicit"
cd "$root"
PAPER=https://arxiv.org/src/1304.3673v1
PKG=https://cran.r-project.org/src/contrib/rstiefel_1.0.1.tar.gz
MM=https://micro.mamba.pm/api/micromamba/linux-64/2.10.0
PAPER_SHA=d8303682e80ff50965ab1b695e0c756a938292b020aca74958cde05970eb43d4
PKG_SHA=ef3981285254e389097b06b18894a35b4c6d42a3a69ad942e3857d2ca6917618
MM_SHA=9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b

# Fetch public sources and micromamba. Network is confined to this fetch step.
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; cd /work; curl -fsSL --retry 2 -o paper.tar.gz '$PAPER'; curl -fsSL --retry 2 -o rstiefel_1.0.1.tar.gz '$PKG'; curl -fsSL --retry 2 -o mm.tar.bz2 '$MM'; mkdir -p mm; tar -xjf mm.tar.bz2 -C /work/mm bin/micromamba; test \"\$(/work/mm/bin/micromamba --version)\" = 2.10.0"
tools/sandbox.sh "$ID" -- sh -c "set -e; echo '$PAPER_SHA  /work/paper.tar.gz' | sha256sum -c -; echo '$PKG_SHA  /work/rstiefel_1.0.1.tar.gz' | sha256sum -c -; echo '$MM_SHA  /work/mm.tar.bz2' | sha256sum -c -; tar -tzf /work/paper.tar.gz | grep -Fx rstiefel.tex; tar -xzf /work/rstiefel_1.0.1.tar.gz -C /work; mkdir -p /work/Rlib"
tools/sandbox.sh --fetch "$ID" -- sh -c "/work/mm/bin/micromamba create -y -q -p /work/r -f /work/environment-linux-64.explicit"
tools/sandbox.sh "$ID" -- sh -c "set -e; export PATH=/work/r/bin:\$PATH R_LIBS=/work/Rlib; R CMD INSTALL -l /work/Rlib /work/rstiefel"
# Both executions use the published Section 2.2 statements; the second emits G5's VALUE contract.
tools/sandbox.sh "$ID" -- sh -c "set -e; export PATH=/work/r/bin:\$PATH R_LIBS=/work/Rlib; Rscript --vanilla /work/published_example.R > /work/attempt1.log 2>&1; Rscript --vanilla /work/published_example.R > /work/attempt2.log 2>&1; echo '== attempt 1 =='; cat /work/attempt1.log; echo '== attempt 2 =='; cat /work/attempt2.log"
echo "VALUE posterior_mean_matrix_mse $(awk '/^VALUE posterior_mean_matrix_mse / {print \$3}' "$LOG" | tail -1)"
