# DepthProc MED(1990) under-five mortality coordinate: reproduced

**Verdict: reproduced. Basis: original.** The authors' DepthProc 1.0 package, compiled unchanged, returns the reported L2 median `(73.7, 55.2, 78.0)` for the three bundled 1990 indicators across 162 complete country rows. The registered first coordinate is 73.7 with absolute tolerance 0.05.

## Claim

The queue registration in commit `871cf4f38f1aee4d78d0ec6419122fe1da4ba381` names Section 5, empirical example, `MED(1990)` and registers its first coordinate as 73.7. The paper's arXiv v11 page 47 prints `MED(1990): (73.7; 55.2; 78.0)`. The preserved claim check is in `evidence/claim-check.log`; the paper PDF is `evidence/paper-v11.pdf`.

## Run

The authors' CRAN DepthProc 1.0 source archive matched the registered SHA-256 `70f7f15cc799aef0f9d31b3c59780e5e9b9724cafbb060fc984c3a4e014d71ed`. I installed the package's declared R dependencies and compiler toolchain in the sandbox from the explicit conda lock at `evidence/conda-explicit-linux-64.txt`. The environment uses R 4.3.3, Rcpp 1.1.0, RcppArmadillo 15.0.2_1, ggplot2 3.5.2, rrcov 1.7_7, np 0.60_18, MASS 7.3_60.0.1, lattice 0.22_7, sm 2.2_6.0 and geometry 0.5.2.

The initial `R CMD INSTALL` attempt could not find the conda compiler wrappers because the isolated R environment bin directory was not on PATH. After explicitly adding `/work/r-env/bin` to PATH, the unchanged package built successfully. Both logs are retained as `evidence/original-attempt-no-env-path.log` and `evidence/original-attempt-success.log`. Package installation emitted warnings that `Rscript.exe` was unavailable during two checks, but installation completed and the installed package loaded and ran successfully.

Exact command: `reports/kosiorowski-zawadzki2014-depthproc-un-mortality-l2median/recipe.sh`. It fetches and verifies the archive, installs the locked sandbox environment, builds the authors' package, and runs:

```r
X <- cbind(under5.mort[, 1], inf.mort[, 1], maesles.imm[, 1])
X <- X[complete.cases(X), , drop=FALSE]
depthMedian(X, method="LP", pdim=2, threads=1)
```

The result was `(73.7, 55.2, 78.0)` for 162 complete cases. The clean replay is recorded in `evidence/replay-2026-12-05T041728Z.log`; it agreed with 73.7. `method="LP", pdim=2` selects the package's L2 depth. No source files or claim values were changed.
