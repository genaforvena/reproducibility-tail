# Result: PCAmixdata housing cumulative inertia, dimension 2

## Claim

The registered claim is the cumulative proportion of total inertia in dimensions 1 and 2 for `PCAmix(gironde$housing)`, printed in Section 3.5 of the paper. The paper reports `71.92309%`, with absolute tolerance `0.000005` percentage points.

## Run and evidence

The registered CRAN source archive `PCAmixdata_3.1.tar.gz` was fetched inside `tools/sandbox.sh --fetch` and matched SHA-256 `70d79c479ce86e6541c8c17e5d8cd0f8129beef4788f376b336072c896d5993a`. Its unmodified source installed successfully as `PCAmixdata` 3.1. The authors' bundled `inst/doc/PCAmixdata.R` vignette ran in two fresh Rscript processes, using its bundled `gironde` data. Both printed dimension 2 cumulative inertia `71.92309`; the absolute difference from the registered paper value is zero.

The replay command is `reports/chavent2014-pcamixdata-housing-cum-inertia-dim2/recipe.sh`. It recreates R 4.4.3 from the saved conda-forge explicit lock with micromamba 2.10.0, verifies the archive hash, installs the original package, runs the shipped vignette twice, and requires exact equality before printing the `VALUE` line. The explicit environment package URLs are in `evidence/conda-explicit.txt`; command output is in `evidence/recipe-run.log`. The first original-artifact attempt, including the package install and printed table, is in `evidence/original-attempt.log`. Launcher setup errors that occurred before any package code ran are documented in `evidence/setup-attempts.md`.

## Verdict

**Reproduced** — basis: **original**. The authors' package and vignette ran without source changes and returned the registered value in both runs.
