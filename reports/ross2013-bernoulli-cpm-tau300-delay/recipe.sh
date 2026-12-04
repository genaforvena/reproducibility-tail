#!/usr/bin/env bash
# Rebuild the authors' cpm 2.3 package and rerun the registered Table 2 cell.
set -euo pipefail
ID=ross2013-bernoulli-cpm-tau300-delay
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCRATCH="/mnt/mishe-scratch/reproducibility-tail/$ID"
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$SCRATCH" "$E"
cp "$E/environment-linux-64.explicit" "$SCRATCH/environment-linux-64.explicit"
cp "$E/monte_carlo.R" "$SCRATCH/monte_carlo.R"
exec > >(tee "$LOG") 2>&1

tools/sandbox.sh --fetch "$ID" -- bash -lc '
set -euo pipefail
curl -fL --retry 2 -o /work/cpm_2.3.tar.gz https://cran.r-project.org/src/contrib/cpm_2.3.tar.gz
printf "%s  %s\n" 5d2674a3b5f39c022fa3890bdab27d58cbeec601d9f8f5273567f3290bdbeb1f /work/cpm_2.3.tar.gz | sha256sum -c -
curl -fL --retry 2 -o /work/micromamba https://github.com/mamba-org/micromamba-releases/releases/download/2.10.0-0/micromamba-linux-64
printf "%s  %s\n" 701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd /work/micromamba | sha256sum -c -
chmod +x /work/micromamba
/work/micromamba --version | grep -Fx 2.10.0
printf "%s  %s\n" c3646ae17d9eb9a67db6a73295742a0097e5195ab86ee9d6efd90de8a6df31dd /work/environment-linux-64.explicit | sha256sum -c -
MAMBA_ROOT_PREFIX=/work/mamba /work/micromamba create -y -q -p /work/r-env -f /work/environment-linux-64.explicit
'

tools/sandbox.sh "$ID" -- bash -lc '
set -euo pipefail
mkdir -p /work/pkg /work/Rlib
tar -xzf /work/cpm_2.3.tar.gz --no-same-owner --no-same-permissions -C /work/pkg
/work/micromamba run -p /work/r-env R CMD INSTALL --library=/work/Rlib /work/pkg/cpm
R_LIBS=/work/Rlib /work/micromamba run -p /work/r-env Rscript /work/monte_carlo.R 20000 1
'
cp "$SCRATCH/delays.tsv" "$E/delays.tsv"
