# hirose2012-msgps-diabetes-lasso-table7: partial

**Paper:** Hirose, Tateishi and Konishi (2012), "Efficient algorithm to select tuning parameters in sparse regression
modeling with regularization", arXiv:1109.2411v3, Section 4.2, Table 7, lasso row.

**Claim (registered, unchanged):** coefficients of the lasso at the Cp-selected tuning parameter on the diabetes data,
columns (Intercept) age sex bmi map tc ldl hdl tch ltg glu: 152, 0, -209, 522, 303, -120, 0, -224, 12, 518, 58.
Tolerance 0.5 absolute per coefficient.

**Verdict: partial.** Basis: `original` (the authors' CRAN package, run as documented; the invocation is our script).

| coefficient | paper | ours (msgps 1.3.5) | delta | within 0.5 |
|---|---|---|---|---|
| intercept | 152 | 152.133 | 0.133 | yes |
| age | 0 | 0 | 0 | yes |
| sex | -209 | -208.068 | 0.932 | **no** |
| bmi | 522 | 522.277 | 0.277 | yes |
| map | 303 | 302.379 | 0.621 | **no** |
| tc | -120 | -118.132 | 1.868 | **no** |
| ldl | 0 | 0 | 0 | yes |
| hdl | -224 | -224.111 | 0.111 | yes |
| tch | 12 | 11.019 | 0.981 | **no** |
| ltg | 518 | 517.740 | 0.260 | yes |
| glu | 58 | 58.013 | 0.013 | yes |

Seven of eleven agree; the zero pattern (age and ldl zero) agrees; four values differ by 0.6 to 1.9 units.

**Cause: not established** (recorded as `other`). Two passes agree to six decimals: msgps 1.3 (2012, R 4.2.3) and
msgps 1.3.5 (2022, R 4.6.2). So the package release and the R version do not explain the difference. Untested
candidates: the data copy (we used the `diabetes` object of the lars 1.3 package, already standardized; the paper's
raw file was not available here), the exact df route, and a printed-table difference in the paper. Nothing was tuned.

## Method

- tau2: the paper's Section 2 text says the unbiased error-variance estimate of the most complex model is used.
  We used sum(residuals^2)/(n-p-1) from the full OLS fit = 2932.675537 (`impl/fit-lasso-cp.R`).
- Lasso: msgps's convention is `penalty = "enet"` with `alpha = 0` (the package rejects alpha = 1; the first attempt
  in `evidence/fit-run1.log` halted on that argument and was corrected, not patched).
- Scale: the paper says "standardized coefficients". The lars diabetes matrix is standardized, and the intercept
  (152.13 against the printed 152) shows the same scale, so no rescaling was applied. `stand.coef = TRUE` gave the
  same output (`evidence/fit-run-stand.log`).
- Values: the Cp column of `coef()`.

## Command and pins

- Pass 1 (R 4.6.2 conda-forge, gcc 16.2.0, msgps 1.3.5 from CRAN, lars 1.3): `bash reports/hirose2012-msgps-diabetes-lasso-table7/recipe.sh`
  Output: `evidence/run.log`, `evidence/recipe-run.log`, `evidence/fetch.log`.
- Pass 2 (R 4.2.3 conda-forge, msgps 1.3 from the CRAN archive dated 2012-05-17, sha256
  858180de7de1a9fc6b78e0441a6849a7d61844812f64fc4208adfc4054f27d5b): same `impl/fit-lasso-cp.R`.
  msgps 1.3 does not compile against the R 4.6.2 headers (`evidence/pass2-fetch.log`), so pass 2 used R 4.2.3
  (`evidence/pass2-r42-install.log`, `evidence/pass2-run.log`). The pass-2 commands are not in `recipe.sh`; they are
  the sandbox calls recorded in the log headers.
- Paper text read from arXiv:1109.2411v3 in the sandbox: `evidence/paper-excerpt.txt`.
- Sandbox: `tools/sandbox.sh --fetch` for network steps, then `tools/sandbox.sh` for every run of package code.

## Registration note

The queue entry registers one claim value with an array of eleven paper numbers. The gates and the ledger need one
numeric value per claim value, so the same eleven numbers and the same 0.5 tolerance are recorded one per coefficient
in `result.json`. No number or tolerance was changed. See `note-to-scout.md`.

## What would change the verdict

- A raw Efron et al. diabetes file with the paper's column scaling that reproduces the four values (the result would
  move to `reproduced`; the lars copy is the likely difference, and it is the first thing to test).
- The paper's data or code from its authors (not contacted; contact is a human decision).
