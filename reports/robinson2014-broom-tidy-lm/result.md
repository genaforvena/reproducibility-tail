# Rerun result: broom tidy linear model

**Claim.** Robinson (2014), Section 2, the `wt` row's `estimate` from `tidy(fit)`, where `fit <- lm(mpg ~ wt + qsec, data = mtcars)`. The registered paper value is -5.047982 with absolute tolerance 0.0000005.

**Observed value.** -5.047981982843277 in both independent Rscript processes. Absolute difference from the printed paper value: 1.7156723e-8. **Verdict: reproduced. Basis: original.** The author's broom 0.3.4 source was installed without edits and the paper's Section 2 code ran as written.

**Exact clean recipe:** `reports/robinson2014-broom-tidy-lm/recipe.sh`. It fetches the paper source at `39ddd9ad70e9a10b9a3904950d6358a367d9f327` (SHA-256 `af11bfbf29aab3a987c7d4b0c3350678d4f1dc9d6bde35397c7def94bf015460`) and broom source at `9b521e1cd60f4ad11853c1d19244e23efe75b0f2` (SHA-256 `3122dd8a24b9feadf88d30b78c75e372a6fc9eadec10e6a9593c046a5e985b8f`). Both the build and run use `tools/sandbox.sh`; network is enabled only for fetch and conda installation. Environment: R 4.5.3, x86_64 conda-forge, with every package URL pinned in `evidence/conda-lock.txt`. The paper's own `sessionInfo.txt` documents R 3.1.1 and broom 0.3.4; this run keeps the broom source at that documented version while using the recorded modern R environment.

**Evidence.** `evidence/original-attempt.log` is the original package install and two paper-code runs. `evidence/recipe-run.log` records a full clean rebuild, archive hash checks, package install and two matching values. `evidence/source-inspection.txt` records the authors' session information, exact paper code locations (Section 2, lines 61–72), and broom package metadata. `evidence/conda-lock.txt` pins the environment. The implementation driver preserves those paper lines and extracts the registered coefficient in `impl/run.R`.

G1, G2, G3, and G5 pass; the clean replay on 2026-12-06 agrees with the recorded value. G6 is not applicable.

The first clean-recipe attempt failed at conda environment installation because the explicit lock capture included a display header. The failure and recovery are preserved in `evidence/recipe-attempt-01.txt`; the corrected full recipe passed from a clean scratch directory.

## Replay observation — 2026-12-06

The first scheduled replay did not run the recipe to a value: the pinned paper archive fetch returned HTTP 500 (`evidence/replay-not-run-2026-12-06T193934Z.log`). A later clean replay ran the authors' source and emitted the same numeric value, but its source log used `wt_coefficient_estimate` while the registered claim name is `wt coefficient estimate` (`evidence/replay-2026-12-06T194132Z.log`).

I repaired the recipe's extraction to match the source log's internal token and field layout; the final recipe output uses the registered spaced claim name. One intermediate clean attempt exposed an incorrect field index and is retained in `evidence/replay-2026-12-06T204322Z.log`. The successful clean replay command was `rtk python3 tools/replay.py --repo . --id robinson2014-broom-tidy-lm`; it ran the pinned R 4.5.3 conda-forge environment and returned `AGREES: agrees with the record`, with `VALUE wt coefficient estimate -5.047981982843277` (`evidence/replay-2026-12-06T204439Z.log`). `result.json` now records G5 pass. The earlier mismatch remains in the replay history as a name-format failure, not a numeric discrepancy.
