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

## Next action

Recover the same public ZIP through an accessible published route, checking the publisher's link and public mirrors only for this paper's supplement. Then pin its hash and inspect the supplied driver/data before any analysis execution. The original package is installed and loads, but the registered Table 1 analysis has not run because its data/driver are missing; do not patch or reimplement until the remaining original attempt is completed or the missing input is evidenced.

## Limits

This establishes a bounded transport failure from the DOI redirect path, not that the supplement is unavailable. The package code has only been installed and loaded; the Table 1 analysis itself has not been executed. Disk-floor was `free=63.1GiB floor=60 scratch=5.93GiB cap=20` before environment setup and `free=60.8GiB floor=60 scratch=8.03GiB cap=20` after removing the micromamba cache.
