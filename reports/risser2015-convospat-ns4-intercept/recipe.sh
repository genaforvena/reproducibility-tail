#!/usr/bin/env bash
# Rebuilds and reruns the rerun value for risser2015-convospat-ns4-intercept.
# Usage: recipe.sh [fetch|run]   (no argument = fetch, then run)
# fetch (network, inside the sandbox --fetch step): micromamba 2.10.0 (sha256 checked), conda-forge r-base 4.6.2
#   (the same R pin as the warr2012 rerun) plus the convoSPAT imports (ellipse, fields, geoR, MASS, plotrix) plus StatMatch's own imports (proxy, survey, lpSolve, ggplot2, dplyr),
#   then StatMatch 1.4.2 (CRAN archive; imported by convoSPAT but used only in its prediction plot code, not the fit), then the CRAN archive tarball convoSPAT 1.1.1 (sha256 fb5239b4...459e), installed with R CMD INSTALL.
# run (no network): impl/run_ns4.R, the NS4 fit on the package's own USprecip97.RData; prints VALUE lines.
set -euo pipefail
ID=risser2015-convospat-ns4-intercept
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
    MAMBA_ROOT_PREFIX=/work/mamba ./bin/micromamba create -y -q -p /work/env -c conda-forge r-base=4.6.2 r-ellipse r-fields r-geor r-mass r-plotrix r-proxy r-survey r-lpsolve r-ggplot2 r-dplyr; \
    MAMBA_ROOT_PREFIX=/work/mamba ./bin/micromamba env export -p /work/env --explicit > /work/env-explicit.txt; \
    export PATH=/work/env/bin:\$PATH; Rscript -e 'R.version.string; packageVersion(\"fields\"); packageVersion(\"geoR\")'; \
    curl -fsSL https://cran.r-project.org/src/contrib/Archive/convoSPAT/convoSPAT_1.1.1.tar.gz -o convoSPAT_1.1.1.tar.gz; \
    printf '%s  %s\\n' fb5239b4ced54e79b00f59e10ca9f419780823fa2d3ff178169dea7b6d51459e convoSPAT_1.1.1.tar.gz | sha256sum -c -; \
    curl -fsSL https://cran.r-project.org/src/contrib/Archive/StatMatch/StatMatch_1.4.2.tar.gz -o StatMatch_1.4.2.tar.gz; \
    R CMD INSTALL --no-test-load -l /work/lib StatMatch_1.4.2.tar.gz; \
    R CMD INSTALL --no-test-load -l /work/lib convoSPAT_1.1.1.tar.gz" > "$E/recipe-fetch.log" 2>&1
fi
if [ "$step" = run ] || [ "$step" = all ]; then
  mkdir -p "$SCR"; cp "$root/reports/$ID/impl/run_ns4.R" "$SCR/"
  cd "$root"
  tools/sandbox.sh "$ID" -- bash -c 'set -euo pipefail; export PATH=/work/env/bin:$PATH R_LIBS=/work/lib; cd /work; Rscript run_ns4.R' > "$E/recipe-run.log" 2>&1
  awk '/^VALUE /{print}' "$E/recipe-run.log" | tee "$E/values.txt"
fi
