# Li and Ding exact ACE interval

## Claim and result

Section 4, Table 1 reports method 3's exact 95% confidence interval `[-1, 14]` for `nτ` from observed table `(1,1,1,13)`. Both endpoints were registered with zero absolute tolerance. The rerun produced `[-1, 14]`, so the verdict is **reproduced**, basis **reimplemented**.

## Method and evidence

The article states that technical details and R code are in its Supplementary Material. The registered arXiv v1 source archive was fetched inside the network-enabled sandbox (11,662 bytes; SHA-256 `24236d36a68fe74e93a7ebd8ac1da728907aeb3517f566575ecd204d98c22b89`) and contains only the TeX manuscript and bibliography. The Wiley public supplementary endpoint returned HTTP 403. The attempt and its limits are in `evidence/original-attempt.log`; no paper code was run.

`impl/interval.py` follows Section 3: it enumerates exact two-sided randomization p-values for potential tables, uses the paper's compatibility inequality and threshold construction, then applies outcome-label symmetry for the upper endpoint. Assignment probabilities are accumulated as integer combinatorial counts, avoiding floating-point decisions at the 0.05 cutoff. A separate direct enumeration over labeled assignments in `impl/crosscheck.py` independently returns `[-1, 14]`.

## Rebuild and environment

Exact command: `bash reports/li2016-ace-exact-ci-table1/recipe.sh`.

The recipe fetches and hash-checks the public manuscript, retries the supplement endpoint, then runs both implementations in `tools/sandbox.sh`. The computation used Python 3.12.3 and the standard library only. Two clean runs from removed scratch directories printed the same `VALUE` lines, and the canonical `tools/replay.py` replay agreed at 2026-12-04 01:12 UTC. Logs are in `evidence/recipe-run.log`, `evidence/replay-2026-12-04T011100Z.log` and `evidence/replay-2026-12-04T011212Z.log`. Environment and sandbox limits are recorded in `evidence/environment-pins.txt`.
