#!/usr/bin/env bash
# Rebuilds and reruns the rerun value for yi2015-hqreg-riboflavin-tau50-maxD.
# Usage: recipe.sh [fetch|run]   (no argument = fetch, then run)
# fetch (network, inside the sandbox --fetch step): micromamba 2.10.0 (sha256 checked, same pin as the risser rerun),
#   conda-forge r-base 4.6.2 plus r-quantreg, then hqreg 1.2 from the CRAN archive (dated 2016-02-17, the latest
#   release before the paper's v2 date of 20 May 2016) installed with --no-deps, then hdi 0.1-7 from the CRAN archive
#   (data only: riboflavin.rda is loaded from the tarball, hdi itself is not installed).
# patch: R_Calloc/R_Free rename in a copy of hqreg.c (basis patched), then build. probe: time one lambda (blocked at cost cap).
set -euo pipefail
ID=yi2015-hqreg-riboflavin-tau50-maxD
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
E="$root/reports/$ID/evidence"
step="${1:-all}"
mkdir -p "$E"
if [ "$step" = fetch ] || [ "$step" = all ]; then
  rm -rf "$SCR"; mkdir -p "$SCR"
  cd "$root"
  tools/sandbox.sh --fetch "$ID" -- bash -c "set -euo pipefail; cd /work; mkdir -p bin lib; \
    curl -fsSL https://github.com/mamba-org/micromamba-releases/releases/download/2.10.0-1/micromamba-linux-64.tar.bz2 -o mm.tar.bz2; \
    tar -xjf mm.tar.bz2 -C bin --strip-components=1 bin/micromamba; \
    printf '%s  %s\\n' b813cc5aee0d6a09b0367083d3938228f7ac4fd67f24d4b7210758d28e176593 bin/micromamba | sha256sum -c -; \
    MAMBA_ROOT_PREFIX=/work/mamba ./bin/micromamba create -y -q -p /work/env -c conda-forge r-base=4.6.2 r-quantreg; \
    MAMBA_ROOT_PREFIX=/work/mamba ./bin/micromamba env export -p /work/env --explicit > /work/env-explicit.txt; \
    export PATH=/work/env/bin:\$PATH; Rscript -e 'R.version.string; packageVersion(\"quantreg\")'; \
    curl -fsSL https://cran.r-project.org/src/contrib/Archive/hqreg/hqreg_1.2.tar.gz -o hqreg_1.2.tar.gz; \
    R CMD INSTALL --no-test-load --no-docs -l /work/lib hqreg_1.2.tar.gz; \
    curl -fsSL https://cran.r-project.org/src/contrib/Archive/hdi/hdi_0.1-7.tar.gz -o hdi_0.1-7.tar.gz; \
    mkdir -p /work/hdi && tar -xzf hdi_0.1-7.tar.gz -C /work/hdi; ls -l /work/hdi/hdi/data; \
    sha256sum hqreg_1.2.tar.gz hdi_0.1-7.tar.gz" > "$E/recipe-fetch.txt" 2>&1
  cat "$E/recipe-fetch.txt"
fi
if [ "$step" = patch ] || [ "$step" = all ]; then
  cd "$root"
  tools/sandbox.sh "$ID" -- bash -c "set -euo pipefail; export PATH=/work/env/bin:\$PATH; cd /work; \
    rm -rf hqreg-src lib-patched; mkdir -p hqreg-src lib-patched; tar -xzf hqreg_1.2.tar.gz -C hqreg-src; \
    sed -i 's/\\bCalloc(/R_Calloc(/g; s/\\bFree(/R_Free(/g' hqreg-src/hqreg/src/hqreg.c; \
    R CMD INSTALL --no-test-load --no-docs -l /work/lib-patched hqreg-src/hqreg; \
    Rscript -e '.libPaths(c(\"/work/lib-patched\", .libPaths())); packageVersion(\"hqreg\")'" > "$E/patched-build.txt" 2>&1
  cat "$E/patched-build.txt" | tail -5
fi
if [ "$step" = probe ]; then
  # Not part of 'all': the full run is not started while the probe shows the cost cap (see result.md).
  cd "$root"
  cp "$here/impl/time_lambda.R" "$SCR/time_lambda.R"
  SANDBOX_WALL_SECONDS=420 tools/sandbox.sh "$ID" -- bash -c 'export PATH=/work/env/bin:$PATH; Rscript /work/time_lambda.R' > "$E/time-lambda.txt" 2>&1 || true
  cat "$E/time-lambda.txt"
fi
