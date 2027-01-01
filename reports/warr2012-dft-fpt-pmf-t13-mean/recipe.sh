#!/usr/bin/env bash
# Rebuilds the rerun value for warr2012-dft-fpt-pmf-t13-mean.
# Fetch (network, inside the sandbox --fetch step): micromamba 2.10.0 (sha256 checked) and conda-forge
# r-base 4.6.2 (the same R pin as the cornillon rerun). Run (no network): impl/warr2012.R, the paper's
# Appendix R code (arXiv:1212.6546v1, PDF p.13) transcribed verbatim, plus a mean line.
set -euo pipefail
ID=warr2012-dft-fpt-pmf-t13-mean
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
E="$root/reports/$ID/evidence"
rm -rf "$SCR"
mkdir -p "$SCR"
cp "$root/reports/$ID/impl/warr2012.R" "$SCR/"
cd "$root"
tools/sandbox.sh --fetch "$ID" -- bash -c "set -euo pipefail; cd /work; mkdir -p bin; curl -fsSL https://github.com/mamba-org/micromamba-releases/releases/download/2.10.0-1/micromamba-linux-64.tar.bz2 -o mm.tar.bz2; tar -xjf mm.tar.bz2 -C bin --strip-components=1 bin/micromamba; printf '%s  %s\\n' b813cc5aee0d6a09b0367083d3938228f7ac4fd67f24d4b7210758d28e176593 bin/micromamba | sha256sum -c -; MAMBA_ROOT_PREFIX=/work/mamba ./bin/micromamba create -y -q -p /work/env -c conda-forge r-base=4.6.2; MAMBA_ROOT_PREFIX=/work/mamba ./bin/micromamba env export -p /work/env --explicit > /work/env-explicit.txt; export PATH=/work/env/bin:\$PATH; Rscript -e 'R.version.string'" > "$E/recipe-fetch.log" 2>&1
tools/sandbox.sh "$ID" -- bash -c 'set -euo pipefail; export PATH=/work/env/bin:$PATH; cd /work; Rscript warr2012.R' > "$E/recipe-run.log" 2>&1
awk '/^VALUE /{print}' "$E/recipe-run.log" | tee "$E/values.txt"
