# Nicholson HLag original-artifact attempts

Queue entry: `nicholson2020-hlag-elementwise-gdp-fyff-lags`, registered 2026-12-04T02:46:22Z. Queue commit: `9eb6823d3b84460f1ab01b633fca690ae82ce698`. The report claim was committed at 2026-12-04T05:18:00Z in commit `ce59c4d` before running code.

Author artifact: `https://github.com/wbnicholson/HLAG`, commit `2136b24480050d98aec7d46d464173508fcd9344`. Its README directs the user to run `code/Application/FRED/mediumlarge.R`. Every invocation below used `tools/sandbox.sh` with the paper's checkout and scratch directory `/mnt/mishe-scratch/reproducibility-tail/nicholson2020-hlag-elementwise-gdp-fyff-lags`; no paper code ran outside the sandbox.

1. `cd /work/HLAG/code/Application/FRED && Rscript mediumlarge.R`; failed immediately: `Rscript: command not found`. Log: `original-attempt-1.log`.
2. Same script with R 4.3.3 and initial conda package set; failed in author package preflight because `R.matlab` was missing and `install.packages()` had no CRAN mirror. Log: `original-attempt-2.log`.
3. Same script with R 4.3.3, Rcpp 1.1.0, RcppArmadillo 15.0.2, declared packages, `bigtime` 0.2.3 and `R.matlab` 3.8.1; failed compiling `mainfunctionsinC.cpp:595`, where `max(groups)` triggers an invalid static cast in Rcpp sugar. Log: `original-attempt-3.log`.
4. Same script with Rcpp 1.0.10 and RcppArmadillo 15.0.2; failed before script execution because the installed RcppArmadillo requires Rcpp >=1.0.12. Log: `original-attempt-4.log`.
5. Same script with Rcpp 1.0.12 and RcppArmadillo 15.0.2; same `mainfunctionsinC.cpp:595` compile error as attempt 3. Log: `original-attempt-5.log`.
6. Same script with Rcpp 1.0.10 and RcppArmadillo 0.12.8.4.0; same `mainfunctionsinC.cpp:595` compile error. Log: `original-attempt-6.log`.

The first two failures are recovered toolchain/setup gaps. The remaining four show the documented source does not compile under the tried Rcpp/Armadillo combinations.

## Focused patched evaluation (2026-12-04)

The two source compatibility edits in the scratch checkout were: replace `max(groups)` in `ThreshUpdateOO` with per-group max/count logic matching the neighboring author function `ThreshUpdate`, and replace the redundant matrix-class guard with `!is.matrix()` after the preceding normalization. The exact diff is kept in `evidence/source-compatibility.patch` (SHA-256 `668301b14953bae5d01e625f41341e9882005835e1c08cba92f3d8f034b23dd5`). The pristine mainfunctionsinR.R pre-edit source hash was `d8a62b235a04968a10883fb91b3053b45f2c82607c43460777c0787d25059d1e`; the author commit remained `2136b24480050d98aec7d46d464173508fcd9344`.

Attempts 1–3 on the full `mediumlarge.R` script used the sandbox. Attempt 1 failed because `/work/renv/bin` was missing from PATH (`patched-attempt-1.log`). Attempt 2 compiled the C++ and reached the matrix-class guard error (`patched-attempt-2.log`). Attempt 3 used `/work/renv/bin` on PATH and completed the target `HVARELEM` evaluation, then proceeded into later models without persisting `resHELEM` (`patched-attempt-3.log`). Its final value for the registered count is therefore unknown.

Focused driver: `evidence/focused-hvarelem.R` (SHA-256 `8ddbcf49de0a0c01fe30611722c6e6801d1f07ec318de848f78b4c310a2066ef`). It follows `mediumlarge.R`'s selected 40-series panel, `p=4`, `h=1`, rolling split (`T1=floor(nrow(Y)/3)+p`, `T2=floor(2*nrow(Y)/3)+p`), `HVARELEM`, grid `c(50,10)`, `recursive=TRUE`, `standardize=TRUE`, `train_roll=TRUE`, and `test_roll=TRUE`. It reads `betaPred` and prints the four GDP-row coefficients for the third series' four lag columns, plus their exact nonzero count. It does not serialize the full matrix.

Focused attempt 4 ran as `SANDBOX_WALL_SECONDS=1100 tools/sandbox.sh nicholson2020-hlag-elementwise-gdp-fyff-lags -- env PATH=/work/renv/bin:$PATH /work/renv/bin/Rscript /work/focused-hvarelem.R`; it failed because `cv.BigVAR` reads global `standardize`, which the full author script sets. Log: `patched-attempt-4.log`.

Focused attempt 5 used the same command after adding `standardize` and `recursive`; it reached CV but failed because the author's function also reads global `train_roll`. The full script sets `train_roll` and `test_roll` to true. Log: `patched-attempt-5.log`.

Focused attempt 6 used the corrected driver with the default BLAS environment. It completed under the sandbox and printed `PANEL 238 40 GDPC1,CPIAUCSL,FEDFUNDS,PPIACO`, `BETAPRED_DIM 40x161`, `FYFF_ALIAS FEDFUNDS`, coefficients `0,0,0,0`, and `VALUE gdp251_fyff_lag_count 0`. Log: `patched-attempt-6.log`.

Focused attempt 7 repeated attempt 6 with `OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1` explicitly set. It printed the same panel, coefficient matrix dimensions, four zero coefficients, and value 0. Log: `patched-attempt-7.log`.

These are measurements for the source script's `GDPC1`/`FEDFUNDS` series over 238 rows. The pre-registered claim names `GDP251`/`FYFF`; the queue's cost note describes 195 quarters. The mapping and sample identity are not established by the current artifact, so neither zero is recorded as `ours` for the registered claim. The claim remains blocked pending scout reconciliation; no claim or tolerance was edited.
