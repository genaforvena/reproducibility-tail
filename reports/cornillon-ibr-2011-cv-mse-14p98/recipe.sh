#!/usr/bin/env bash
# Rebuilds the rerun verdict for cornillon-ibr-2011-cv-mse-14p98 (basis: patched).
# Fetch (network, inside the sandbox --fetch step): micromamba 2.10.0 (sha256 checked), conda-forge
# r-base 4.6.2 + r-mgcv 1.9.4 + C/C++/Fortran compilers, and CRAN ibr_2.4-2.tar.gz (sha256 checked).
# Run (no network): the paper's Section 4 loop, transcribed in impl/section4.R, with the ibr call ported
# to the installed interface (see impl/section4.R header). RNG: sample.kind = 'Rounding' (registered caveat).
set -euo pipefail
ID=cornillon-ibr-2011-cv-mse-14p98
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
E="$root/reports/$ID/evidence"
rm -rf "$SCR"
mkdir -p "$SCR"
cp "$root/reports/$ID/impl/section4.R" "$SCR/"
cd "$root"
tools/sandbox.sh --fetch "$ID" -- bash -c "set -euo pipefail; cd /work; mkdir -p bin; curl -fsSL https://github.com/mamba-org/micromamba-releases/releases/download/2.10.0-1/micromamba-linux-64.tar.bz2 -o mm.tar.bz2; tar -xjf mm.tar.bz2 -C bin --strip-components=1 bin/micromamba; printf '%s  %s\\n' b813cc5aee0d6a09b0367083d3938228f7ac4fd67f24d4b7210758d28e176593 bin/micromamba | sha256sum -c -; MAMBA_ROOT_PREFIX=/work/mamba ./bin/micromamba create -y -q -p /work/env -c conda-forge r-base=4.6.2 r-mgcv=1.9.4 c-compiler cxx-compiler fortran-compiler; MAMBA_ROOT_PREFIX=/work/mamba ./bin/micromamba env export -p /work/env --explicit > /work/env-explicit.txt; export PATH=/work/env/bin:\$PATH; Rscript -e 'R.version.string; packageVersion(\"mgcv\")'; curl -fsSL https://cran.r-project.org/src/contrib/ibr_2.4-2.tar.gz -o ibr_2.4-2.tar.gz; printf '%s  %s\\n' d7dd3731eb9e3a141b89f3746c508ef3248a883322df4fa2ca6913620f04a0cb ibr_2.4-2.tar.gz | sha256sum -c -; mkdir -p /work/rlib; R CMD INSTALL --library=/work/rlib ibr_2.4-2.tar.gz" > "$E/recipe-fetch.log" 2>&1
tools/sandbox.sh "$ID" -- bash -c 'set -euo pipefail; export PATH=/work/env/bin:$PATH; cd /work; Rscript section4.R Rounding' > "$E/recipe-run.log" 2>&1
awk '/^VALUE /{print}' "$E/recipe-run.log" | tee "$E/values.txt"
