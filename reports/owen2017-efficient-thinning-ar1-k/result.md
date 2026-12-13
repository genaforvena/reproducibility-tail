# Rerun result: Owen (2017), efficient thinning for AR(1)

- **Claim:** Table 1, θ=1 and ρ=0.99, optimal thinning factor `k=39` (absolute tolerance 0.5).
- **Paper value:** 39
- **Our value:** 39
- **Verdict:** reproduced
- **Basis:** original authors’ Appendix R code
- **Exact command:** `bash reports/owen2017-efficient-thinning-ar1-k/recipe.sh`
- **Environment pins:** arXiv `1510.07727v7`, SHA-256 `553807f88c20c233e1769eb4a2ced0c702f9e569925aeb0014338ee9d0fedb26`; micromamba 2.10.0; R 4.4.3 from the recorded conda-forge explicit package list. The code ran inside `tools/sandbox.sh`.
- **Evidence:** `evidence/original-attempt.log` records `AUTHOR_KOPT 39` and `VALUE optimal thinning factor at theta 1 rho 0.99 39`; `evidence/appendix.sha256` records the extracted code hash. The earlier failed invocation is preserved in `evidence/original-attempt-invocation-error.log`.
- **G3:** the recipe’s clean environment execution produced 39 from both the authors’ direct `kopt` call and the registered value call. A separate clean replay will record G5.
