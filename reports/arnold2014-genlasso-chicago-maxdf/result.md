# Arnold and Tibshirani (2014): Chicago generalized-lasso maximum df

## Claim

Section 6 reports a maximum degrees of freedom of 34 among the first 2,500 fused-lasso path steps for Chicago burglary proportions. The registered tolerance is exact (`tol_abs: 0`).

## Result

**Blocked; no claim value was produced.** The registered CRAN source archive downloaded with its expected SHA-256 and the authors' `genlasso` 1.6.1 package installed and loaded in the sandbox. The archive contains the algorithm package but no Chicago application script or data. Section 6 identifies the broad inputs and reports 2,167 block groups and 14,060 neighboring-block connections, but it does not define the exact crime-record snapshot and filtering, handling of missing/out-of-bound coordinates, point-to-polygon join, census geography/household data release, or adjacency construction. These choices determine the response vector and graph, so selecting them would amount to guessing inputs for an exact integer claim.

No number is reported as ours. This is a specification block, not evidence that the paper's result failed to reproduce. No code was patched or reimplemented.

## Original attempt and environment

The original artifact was tried first. In the network-enabled fetch step, the registered 46,492-byte CRAN archive was downloaded and matched SHA-256 `dd2d6b7b17ceef4ef058ef559d658bddb52c2949d9c8401370d56e86c9d7172e`. The sandbox initially had no R executable. Micromamba 2.10.0 installed R 4.4.3, Matrix 1.7_6, igraph 2.3.4, and the conda-forge GCC 16.2.0 toolchain. With network disabled, `R CMD INSTALL /work/genlasso_1.6.1.tar.gz` succeeded and `library(genlasso)` loaded version 1.6.1. The source archive has no Chicago script, data, tests, or vignettes.

Exact commands:

```sh
tools/sandbox.sh --fetch arnold2014-genlasso-chicago-maxdf -- bash -c 'curl -fL --retry 2 https://cran.r-project.org/src/contrib/genlasso_1.6.1.tar.gz -o /work/genlasso_1.6.1.tar.gz && sha256sum /work/genlasso_1.6.1.tar.gz && tar -tzf /work/genlasso_1.6.1.tar.gz | head -100'
tools/sandbox.sh --fetch arnold2014-genlasso-chicago-maxdf -- bash -c 'mkdir -p /work/bin && curl -fsSL https://micro.mamba.pm/api/micromamba/linux-64/latest | tar -xj -C /work/bin --strip-components=1 bin/micromamba && /work/bin/micromamba --version && /work/bin/micromamba create -y -p /work/r-env -c conda-forge r-base=4.4 r-matrix r-igraph'
tools/sandbox.sh arnold2014-genlasso-chicago-maxdf -- bash -c 'set -o pipefail; /work/bin/micromamba run -p /work/r-env R CMD INSTALL /work/genlasso_1.6.1.tar.gz 2>&1 | tee /work/original-attempt.log; status=${PIPESTATUS[0]}; if [ "$status" -eq 0 ]; then /work/bin/micromamba run -p /work/r-env Rscript -e '\''library(genlasso); cat("PACKAGE_VERSION", as.character(packageVersion("genlasso")), "\\n")'\'' 2>&1 | tee -a /work/original-attempt.log; status=${PIPESTATUS[0]}; fi; exit "$status"'
```

`recipe.sh` repeats the G1 package build and load. It cannot emit the registered `VALUE` until the missing preprocessing specification is supplied. The archive contents are listed in `evidence/artifact-inventory.txt`; the paper evidence is summarized in `evidence/paper-section-6-notes.txt`; environment pins and source hashes are in `evidence/environment-pins.txt`; original build/load output is in `evidence/original-attempt.log`.

## Follow-up needed

The scout should check whether the authors' application data/code exists outside the registered CRAN package, or revise the registration only if a source can define the exact geographic data and preprocessing. See `note-to-scout.md`.
