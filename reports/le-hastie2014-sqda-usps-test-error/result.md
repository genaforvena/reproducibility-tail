# Le and Hastie (2014): SQDA USPS test error

**Claim:** Section 2, Table 1, row “Test error”, SQDA column: `0.042`, with the registered absolute tolerance `0.0005`. The claim and tolerance were not changed.

**Observed run:** the paper-based implementation produced `0.0301204819277` (10 errors among 332 held-out 3s and 8s) under the registered seed 1. A second fold seed (2) also produced 10/332. A 101-point lambda grid at seed 1 again selected lambda 0 and produced 10/332. These are observations from this implementation, not a verdict against the paper's number.

**Verdict: blocked (cause: unstated-parameter).** The paper states that tuning uses five-fold cross-validation but does not state the fold assignment or the lambda grid. The registered seed fixes this plant's stream; it cannot establish the paper's missing fold assignment. Because the selected lambda can depend on the unspecified candidate grid, the observed error cannot establish reproduction or non-reproduction. See `note-to-scout.md`.

**Basis:** `reimplemented`. The downloaded JGL artifact supplies a group graphical-lasso optimizer but no SQDA classifier, CV wrapper or USPS evaluation script. The implementation in `impl/sqda_usps.R` follows the paper's discriminant function (Eq. 1), group-penalized precision objective (Eq. 5), two-by-two pixel averaging and five-fold training CV. It uses a stratified assignment, an evenly spaced grid from zero to the group-lasso threshold, and never uses the test set for tuning. These choices are recorded because the paper does not specify them.

## Attempts and evidence

- Queue registration: `queue/le-hastie2014-sqda-usps-test-error.json`, last touched by commit `b3b41b332ed06f8736fb5fed8990e65a99fb9fe2`. Claim marker committed first as `be62ac1`.
- Original artifact attempt: `evidence/original-attempt.log` records installation of JGL 2.3.2 and ElemStatLearn 2015.6.26.2, a successful run of JGL's shipped group-lasso example, and the USPS class counts. The JGL package contains the optimizer, not the paper's classifier/evaluation workflow, so it could not produce the registered claim.
- `evidence/fetch-original.log` records the archive SHA-256 values: JGL `c2b7f32f19f4c2bdf4e3782ed2b727fc5ddc45681fd35605531376b581c85b7f`; ElemStatLearn `a0f94a72f6188a0a5c855e3362b6b849bf7fd14efc2d824a8d2581f8bb1bd7fa`; paper PDF `3fd18ab3d92bf017dc3c396376400c09a3451b3e6c0c0588ebd15ea5816af6fe`. Both data/package hashes match the frozen queue entry.
- Clean recipe pass `evidence/pass1-final.log`: R 4.3.3, igraph 2.1.4, JGL 2.3.2, ElemStatLearn 2015.6.26.2; seed 1, stratified five-fold CV, 21-point grid; `VALUE SQDA USPS test error 0.0301204819277`.
- Sensitivity pass `evidence/pass2-seed2.log`: same environment and recipe code, seed 2; 10/332 errors and the same value.
- Grid refinement `evidence/pass3-seed1-grid101.log`: seed 1 and 101-point training-only grid; 10/332 errors and the same value. `evidence/environment-pins.txt` records the environment and numerical libraries.
- Exact rebuild command: `reports/le-hastie2014-sqda-usps-test-error/recipe.sh`. It downloads only the registered public artifacts and pinned micromamba archive in the sandbox fetch step, checks hashes, installs R packages offline and runs the implementation in the sandbox.

G1 and G2 pass. G3 is `na` because the result is blocked before a verdict can be assigned; G5 and G6 are `na`. The failed/limited original artifact path and all observed runs are retained in `evidence/`.
