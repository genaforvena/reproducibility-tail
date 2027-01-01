# cornillon-ibr-2011-cv-mse-14p98: reproduced (basis: patched)

Paper: Cornillon, Hengartner, Matzner-Lober, "Iterative Bias Reduction Multivariate Smoothing in R: The ibr
Package", arXiv:1105.3605v1 (2011), Section 4, pp. 17-18. Claim registered at queue commit in `queue/cornillon-ibr-2011-cv-mse-14p98.json`.

## Claim and result

- Claim: pooled out-of-sample mean squared error of `ibr` over 50 seeded random splits of the ozone data
  (33 test, 297 train), printed as "We get an error of 14.98".
- Paper value: 14.98. Registered tolerance: ±0.005 absolute.
- Our value: 14.981460 (1650 pooled residuals), in both passes (identical bytes).
- Verdict: **reproduced**. |14.981460 − 14.98| = 0.00146 ≤ 0.005.

## Basis: patched, and why

The paper's printed call `ibr(XXA, YA)` is the 2011 matrix interface. The CRAN package that exists today,
ibr 2.4-2 (published 2026-06-02), takes `ibr(formula, data, ...)`. Run as printed, the loop stops at the first
fit with "'data' must be a data.frame, environment, or list" (`evidence/original-attempt-ibr-XXA-YA.log`).
So the original attempt failed, and the run uses a ported call:

    res.ibr <- ibr(y ~ . - 1, data = cbind(y = YA, XXA))
    erreur1.5[...] <- YT - predict(res.ibr, newdata = XXT)

The split logic, seeds `aa <- c(1, 945095059, 162152953)`, `set.seed(aa + i)`, `sample(1:330, 33)` and the
final `mean(erreur1.5^2)` are the paper's own. The only other setting is `RNGkind(sample.kind = 'Rounding')`,
which the registered claim requires: R ≥ 3.6 changed `sample()`, and the 2011 value is reproducible only
under the old sampler. A run under the default sampler would be a different experiment and was not run.

## Limits

- The 2011 ibr release is not in the sandbox. The agreement is with ibr 2.4-2 and its current defaults
  (`criterion = "gcv"`, `df = 1.5`). The paper's text does not state those defaults, so a different default in
  the 2011 version is possible and not tested.
- `set.seed()` uses only the first element of the seed vector, as in the paper's code.

## Environment pins (resolved at fetch)

- micromamba 2.10.0 (sha256 b813cc5a…76593, checked)
- R 4.6.2 (conda-forge r-base), mgcv 1.9.4 (conda-forge r-mgcv 1.9.4), conda-forge c/cxx/fortran compilers
- ibr_2.4-2.tar.gz from CRAN, sha256 d7dd3731eb9e3a141b89f3746c508ef3248a883322df4fa2ca6913620f04a0cb (checked)
- Explicit environment lock written by the recipe to the scratch directory (`/work/env-explicit.txt`), and the
  fetch log is in `evidence/recipe-fetch.log`.

## Command and evidence

- Rebuild and rerun: `reports/cornillon-ibr-2011-cv-mse-14p98/recipe.sh` (fetch, then sandboxed run).
- Script: `impl/section4.R`. Run logs: `evidence/run-pass1-rounding.log`, `evidence/run-pass2-rounding-repeat.log`.
- Original attempt: `evidence/original-attempt-ibr-XXA-YA.log`.
- Compiler and package install logs: `evidence/recipe-fetch-2.log`, `-3.log`, `-4.log` (the earlier fetch
  attempts: mgcv missing, then the compiler not on PATH; both fixed and recorded in order).

## Fidelity check (G2)

The only new piece is the ported call, checked against the paper's text (arXiv 1105.3605v1, Section 4, pp. 17-18,
extracted from the PDF): `XX <- ozone[,-1]`, `Y <- ozone[,1]`, 50 splits, `aa <- c(1,945095059,162152953)`,
`set.seed(aa+i)`, `sample(1:330,33)`, 33 test rows, `mean(erreur1.5^2)`, the "14.98" sentence. Each matches.
The call `ibr(y ~ . - 1, data = cbind(y = YA, XXA))` is the same fit as the printed `ibr(XXA, YA)` under the
current interface (intercept removed, as `ibr` does internally); it is a port, not a change of method.
