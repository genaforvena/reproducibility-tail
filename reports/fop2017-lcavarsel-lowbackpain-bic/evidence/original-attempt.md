# Original artifact attempt

## Public artifact fetch and inspection

On 2026-12-07, ran the registered archive fetch inside `tools/sandbox.sh --fetch fop2017-lcavarsel-lowbackpain-bic`:

```sh
curl -fLsS -o /work/LCAvarsel_1.1.tar.gz https://cran.r-project.org/src/contrib/Archive/LCAvarsel/LCAvarsel_1.1.tar.gz
sha256sum /work/LCAvarsel_1.1.tar.gz
curl -fLsS -D /work/supplement-headers.txt -o /work/supplement.zip https://doi.org/10.1214/17-AOAS1061SUPP
file /work/supplement.zip
unzip -l /work/supplement.zip
```

The package hash matched the frozen registration exactly: `61e548a79a70521c4496ce6da948eb56e314845f55554a7bd2c62296574e0c2b`. The DOI redirected to `https://projecteuclid.org/journals/supplementalcontent/10.1214/17-AOAS1061/supzip_1.zip`, but that endpoint returned an Incapsula challenge HTML page rather than a ZIP; `unzip -l` failed with “End-of-central-directory signature not found.” The response headers/body are retained in the per-paper scratch directory while this run continues.

Inspection of the registered package `DESCRIPTION` (using `tar -xOf`, without executing package code) confirms `LCAvarsel` 1.1 depends on R >= 3.4 and `poLCA` >= 1.4.1, with imports `nnet`, `MASS`, `foreach`, `parallel`, `doParallel`, `GA`, and `memoise`. Its documentation provides `LCAvarsel(Y, G=1:3, search="backward", swap=TRUE, ...)` but no bundled low-back-pain data or analysis driver. The publisher supplement remains necessary to run the authors' Table 1 analysis as documented.

## Original package installation

The authors' registered archive was installed unmodified in the sandbox. The same sandbox `--fetch` invocation installed R and the package dependencies, then ran:

```sh
R CMD INSTALL -l /work/Rlib /work/LCAvarsel_1.1.tar.gz
```

Observed: `* DONE (LCAvarsel)`. Environment at this stage: R 4.5.3; LCAvarsel 1.1; poLCA 1.6.0.2; nnet 7.3-21; MASS 7.3-66; foreach 1.5.2; doParallel 1.0.17; GA 3.2.5; memoise 2.0.1; RcppArmadillo 15.8.0-1; scatterplot3d 0.3-45. A sandboxed `Rscript --vanilla -e 'library(LCAvarsel); cat(as.character(packageVersion("LCAvarsel")), "\\n"); data(package="LCAvarsel")'` loaded the authors' package and reported `Package 'LCAvarsel' version 1.1` and `no data sets found`. Thus the original package installs and loads, but the article's dataset and analysis driver are not in the CRAN archive.

The micromamba package cache was removed from per-paper scratch after installation to preserve disk headroom; the active R environment and installed R packages remain. `checks/disk-floor.py` then reported `free=60.8GiB floor=60 scratch=8.03GiB cap=20` (the site-wide scratch figure includes other paper runs; this run's `/work` is about 2.3 GiB).

## Publisher supplement recovery and original analysis attempt

The live Project Euclid URL was challenged, so I made one narrowly scoped Wayback CDX query for that exact public ZIP. It returned a successful snapshot from `2023-11-22T22:51:16Z` (stored length 83,125 bytes). Fetching the archived publisher URL inside `tools/sandbox.sh --fetch` produced a valid ZIP with SHA256 `39bbab09edf2279357dc72c7d54087c6a7da5529ea05cc9b014fc4c5638d7464`. Contents include `R_code/lowbackpain.txt`, four author functions, a README, and `supplement_information.pdf`. The author README identifies `varselLCA()` as the main function and `lowbackpain.txt` as the study data.

The paper text states that the final data contain 425 patients and 36 binary criteria, that the proposed swap-stepwise search retains 11 criteria and selects 3 classes, and Table 1 prints the registered BIC `-3946.31`. Inspection inside the sandbox found 464 rows, 36 criterion columns plus the diagnosis label, and 425 complete rows after dropping rows with missing values. The supplied `fitLCA.R` defaults to 20 random starts and computes its reported BIC as `2*loglik - npar*log(N)`; the supplied `varselLCA()` defaults to all variables initially. The run driver in `impl/original_run.R` calls the authors' supplied functions unchanged with `G=1:7`, `swap1=TRUE`, `swap2=TRUE`, `parallel=FALSE`, and seed 1. This follows the paper's Section 5 / Table 1 settings and the supplement README.

The original analysis is running in the sandbox under a 900-second wall cap. Its full log is at `/mnt/mishe-scratch/reproducibility-tail/fop2017-lcavarsel-lowbackpain-bic/original.log` while the wake remains active. No output verdict is asserted until it completes.

## Next action

If the current bounded run completes, capture the complete log and exact BIC/selected criteria; if the wall cap fires, preserve the timeout log and resume the original pass at a later wake within the registered cost estimate. After an agreed completion, build `recipe.sh` around the pinned publisher ZIP snapshot and environment.

## Limits

The live DOI endpoint's challenge was recovered through an archived copy of the exact publisher ZIP; the Wayback retrieval and its SHA256 are recorded above. The Table 1 analysis was started using the authors' supplied code, and its final outcome remains pending until the run exits. Disk-floor was `free=63.1GiB floor=60 scratch=5.93GiB cap=20` before environment setup and `free=60.8GiB floor=60 scratch=8.03GiB cap=20` after removing the micromamba cache; the latest check was `free=60.2GiB floor=60 scratch=8.04GiB cap=20`.
