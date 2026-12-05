#!/usr/bin/env bash
# Rebuild the authors' package environment and retry the paper's named benchmark supplement.
# The current official supplement endpoint returns HTTP 403; without its runner/input, no VALUE is known.
set -euo pipefail
ID=lund2016-glam-taxi-objective-gap
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../../.." && pwd)"
E="$here/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
cd "$root"
mkdir -p "$SCRATCH"
cp "$E/environment-explicit.txt" "$SCRATCH/environment-explicit.txt"

# Fetch only the registered source and pinned environment package URLs.
tools/sandbox.sh --fetch "$ID" -- bash -lc 'set -euo pipefail
curl -fLsS https://micro.mamba.pm/api/micromamba/linux-64/2.10.0 -o /work/micromamba.tar.bz2
tar -xjf /work/micromamba.tar.bz2 -C /work bin/micromamba
curl -fLsS https://cran.r-project.org/src/contrib/Archive/glamlasso/glamlasso_2.0.1.tar.gz -o /work/glamlasso_2.0.1.tar.gz
echo "54d80bced01919be3dccfb19dd9a4e08d94928658b319c46a1098c9cc4b607f5  /work/glamlasso_2.0.1.tar.gz" | sha256sum -c -
/work/bin/micromamba create -y -p /work/renv -f /work/environment-explicit.txt
export PATH=/work/renv/bin:$PATH
mkdir -p /work/glamlasso
tar xzf /work/glamlasso_2.0.1.tar.gz -C /work
R CMD INSTALL /work/glamlasso
Rscript -e "library(glamlasso); stopifnot(as.character(packageVersion(\"glamlasso\")) == \"2.0.1\")"
curl -fLsS -A "Mozilla/5.0" "https://www.tandfonline.com/doi/suppl/10.1080/10618600.2017.1279548/supp_file/SuppMatJCGS.zip" -o /work/SuppMatJCGS.zip'
