# Nicholson HLag original-artifact attempts

Queue entry: `nicholson2020-hlag-elementwise-gdp-fyff-lags`, registered 2026-12-04T02:46:22Z. Queue commit: `9eb6823d3b84460f1ab01b633fca690ae82ce698`. The report claim was committed at 2026-12-04T05:18:00Z in commit `ce59c4d` before running code.

Author artifact: `https://github.com/wbnicholson/HLAG`, commit `2136b24480050d98aec7d46d464173508fcd9344`. Its README directs the user to run `code/Application/FRED/mediumlarge.R`. Every invocation below used `tools/sandbox.sh` with the paper's checkout and scratch directory `/mnt/mishe-scratch/reproducibility-tail/nicholson2020-hlag-elementwise-gdp-fyff-lags`; no paper code ran outside the sandbox.

1. `cd /work/HLAG/code/Application/FRED && Rscript mediumlarge.R`; failed immediately: `Rscript: command not found`. Log: `original-attempt-1.log`.
2. Same script with R 4.3.3 and initial conda package set; failed in author package preflight because `R.matlab` was missing and `install.packages()` had no CRAN mirror. Log: `original-attempt-2.log`.
3. Same script with R 4.3.3, Rcpp 1.1.0, RcppArmadillo 15.0.2, declared packages, `bigtime` 0.2.3 and `R.matlab` 3.8.1; failed compiling `mainfunctionsinC.cpp:595`, where `max(groups)` triggers an invalid static cast in Rcpp sugar. Log: `original-attempt-3.log`.
4. Same script with Rcpp 1.0.10 and RcppArmadillo 15.0.2; failed before script execution because the installed RcppArmadillo requires Rcpp >=1.0.12. Log: `original-attempt-4.log`.
5. Same script with Rcpp 1.0.12 and RcppArmadillo 15.0.2; same `mainfunctionsinC.cpp:595` compile error as attempt 3. Log: `original-attempt-5.log`.
6. Same script with Rcpp 1.0.10 and RcppArmadillo 0.12.8.4.0; same `mainfunctionsinC.cpp:595` compile error. Log: `original-attempt-6.log`.

The first two failures are recovered toolchain/setup gaps. The remaining four show the documented source does not compile under the tried Rcpp/Armadillo combinations. No model fit or registered count was produced; `ours` remains UNKNOWN. The next bounded action is a source-level compatibility patch in the scratch copy, with the original source and failed logs retained, followed by a run of the registered method and a G2 fidelity check against the paper. Do not edit the queue claim or its tolerance.
