#!/usr/bin/env bash
# Rebuild and rerun the registered d=10 skew-t normalizing constant with the
# authors' iLaplace and iLaplaceExamples source, without source changes.
set -euo pipefail
ID=ruli2016-improved-laplace-skewt-normalizer
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCRATCH="/mnt/mishe-scratch/reproducibility-tail/$ID"
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$SCRATCH" "$E"
cp "$E/environment-linux-64.explicit" "$SCRATCH/environment-linux-64.explicit"
exec > >(tee "$LOG") 2>&1

# Fetch only public paper code and the pinned environment, inside the sandbox.
tools/sandbox.sh --fetch "$ID" -- bash -lc '
set -euo pipefail
curl -fL --retry 2 -o /work/iLaplace_1.1.0.tar.gz https://cran.r-project.org/src/contrib/Archive/iLaplace/iLaplace_1.1.0.tar.gz
printf "%s  %s\n" afbff7fd8f4db88e40d8245472cb6289203ee115460ce1260b126f3bb817e5fc /work/iLaplace_1.1.0.tar.gz | sha256sum -c -
curl -fL --retry 2 -o /work/iLaplaceExamples-b39fb7da.zip https://github.com/erlisR/iLaplaceExamples/archive/b39fb7da8666d71b3ef57f7320cf0919234e4757.zip
printf "%s  %s\n" 41a05f3e22786a8cd6da44e9e90e3fea5064c7645c00d4acb43726baddbb6a19 /work/iLaplaceExamples-b39fb7da.zip | sha256sum -c -
curl -fL --retry 2 -o /work/micromamba https://github.com/mamba-org/micromamba-releases/releases/download/2.10.0-0/micromamba-linux-64
printf "%s  %s\n" 701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd /work/micromamba | sha256sum -c -
chmod +x /work/micromamba
/work/micromamba --version | grep -Fx 2.10.0
printf "%s  %s\n" 9d9a01662dca93818ddbbcf681a45d7a25e54b8950cdca0623d3f1778bfd3909 /work/environment-linux-64.explicit | sha256sum -c -
MAMBA_ROOT_PREFIX=/work/mamba /work/micromamba create -y -q -p /work/r-env -f /work/environment-linux-64.explicit
'

# Install and run both author packages with the fetch-free sandbox.
tools/sandbox.sh "$ID" -- bash -lc '
set -euo pipefail
mkdir -p /work/pkg /work/examples /work/Rlib
tar -xzf /work/iLaplace_1.1.0.tar.gz --no-same-owner --no-same-permissions -C /work/pkg
unzip -q /work/iLaplaceExamples-b39fb7da.zip -d /work/examples
R_LIBS=/work/Rlib /work/micromamba run -p /work/r-env R CMD INSTALL --library=/work/Rlib /work/pkg/iLaplace
R_LIBS=/work/Rlib /work/micromamba run -p /work/r-env R CMD INSTALL --library=/work/Rlib /work/examples/iLaplaceExamples-b39fb7da8666d71b3ef57f7320cf0919234e4757
R_LIBS=/work/Rlib /work/micromamba run -p /work/r-env Rscript -e "library(iLaplaceExamples); x <- iLap_mvskt(a=4, c=1, m=10, df=3); cat(sprintf(\"VALUE Improved Laplace normalizing constant, d=10, a=4, c=1, nu=3 %.15g\\n\", exp(x[1])))"
'
