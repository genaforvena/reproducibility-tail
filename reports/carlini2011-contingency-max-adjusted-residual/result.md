# Carlini and Rapallo (2011): maximum adjusted residual

**Claim:** Section 3, Example 1 reports the maximum absolute adjusted residual under independence as `1.5670`, with registered absolute tolerance `0.0001`. The claim and tolerance were not edited.

**Rerun:** `1.5669666925`. Its absolute difference from the paper's value is `0.0000333075`, within tolerance. Verdict: **reproduced**. Basis: **reimplemented**.

**Original artifact:** The registered arXiv source URL was fetched inside the sandbox. Its SHA-256 is `ff17c358643481bbed7a6dcd72c6955f2d7748a0d983ea6e3c9ff7938b1d7502`; the complete archive contains `decsci.bst`, `patterns_Arx.bbl`, and `patterns_Arx.tex`, with no executable program or driver. The attempt log preserves an initial shell invocation failure and the successful retry.

**Implementation:** The paper's Section 3, Example 1 prints a 4x4 table and gives the adjusted-residual formula. The implementation uses that table, its row and column sums, and the published formula, with no fitted or unstated parameters. The queue's description says 3x4; the source itself is 4x4. The registered statistic, value, and tolerance remain identifiable, so I calculated the statistic for the published Example 1 table and documented the discrepancy.

**Recipe:** `reports/carlini2011-contingency-max-adjusted-residual/recipe.sh`. It uses CPython 3.12.3 and the standard library only, removes and recreates the paper scratch directory, then runs the implementation via `tools/sandbox.sh` with networking disabled. Two clean runs both printed `VALUE Maximum absolute adjusted residual for Example 1 table 1.5669666925`.

Evidence: `evidence/original-attempt.txt`, `evidence/source-inspection.txt`, `evidence/recipe-runs.txt`, both per-pass `.txt` outputs, and `impl/adjusted_residual.py`. The paper text is available at [arXiv:1102.0927v2](https://arxiv.org/html/1102.0927v2), Section 3, Example 1.
