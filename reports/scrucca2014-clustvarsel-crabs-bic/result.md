# Scrucca et al. (2014): result

## Claim

Section 4.2 reports BIC `-2609.777` for the four-feature Gaussian mixture after BD is accepted in the printed `clustvarsel(X, G = 1:5)` output. The preregistered absolute tolerance is `0.01`; the queue claim is unchanged.

## Verdict

- **Verdict:** `not-reproduced (cause: numerical-discrepancy)` — could not reproduce the registered BIC under these conditions.
- **Basis:** `patched`. The authors' package 2.0 failed with the exact printed call because its default `direction = c("forward", "backward")` is compared as a two-element vector. The package manual lists forward as the default. Supplying the explicit documented default `direction="forward"` lets the original package run without changing its source or the registered method.
- **Our value:** `-2661.0676677379702` at the accepted BD-addition step. Absolute difference from the paper is `51.2906677379702`, outside the `0.01` tolerance.

## Passes

1. R 4.4.3, clustvarsel 2.0, mclust 6.1.1, MASS 7.3-64, BMA 3.18.20, foreach 1.5.2, iterators 1.0.14; micromamba 2.10.0. The explicit-forward invocation returned `-2661.0676677379702`. Full output: `evidence/patched-attempt.log`.
2. R 4.4.2 with the same package versions; the conda packages were built under R 4.4.3 and emitted version warnings. It returned the same value. Full output: `evidence/alternative-attempt.log`; environment change log: `evidence/environment-install-alt.log`.

The second pass confirms the discrepancy across these two R builds. It does not isolate which historical dependency version produced the paper's number. An attempt to fetch guessed mclust 4.3.1 archive returned HTTP 404 before any package code ran; this does not establish that the registered claim is mis-specified.

## Original attempt (G1)

The first sandbox attempt failed to install clustvarsel because BMA, foreach and iterators were absent (`evidence/original-attempt-1.log`). After adding those packages, clustvarsel 2.0 installed and loaded, but the paper's exact call stopped with `the condition has length > 1` (`evidence/original-attempt.log`). The archived function declares `direction = c("forward", "backward")` but does not collapse it with `match.arg`; the branch tests it as a scalar. Its manual documents forward search and the empty-model start. The explicit argument is that documented default, not a fitted or tuned value.

## Exact command and environment

The reproducible command is `reports/scrucca2014-clustvarsel-crabs-bic/recipe.sh`. It fetches and verifies the clustvarsel 2.0 archive (SHA-256 `35f0e5d2cc3b5c298195b8212aa40ac74c2ae2e5c8b48e885dd571ac44468962`), creates the pinned micromamba environment, installs the authors' package, loads `MASS::crabs`, and runs `clustvarsel(X, G=1:5, direction="forward")` in `tools/sandbox.sh`. The recipe prints one `VALUE` line for the BIC at the accepted BD-addition step.

## Evidence

- `evidence/original-attempt-1.log` and `evidence/environment-install-1.log`: initial missing-dependency failure and environment attempt.
- `evidence/original-attempt.log` and `evidence/environment-install.log`: exact-call failure and pinned environment installation.
- `evidence/patched-attempt.log`: canonical recipe run, including its `VALUE` line.
- `evidence/alternative-attempt.log` and `evidence/environment-install-alt.log`: second environment pass and R version change.
- `evidence/recipe-value-filter-error.log`: a failed report-extraction expression; the numerical run completed before extraction failed. It was corrected in the canonical recipe.
- `evidence/mclust-4.3.1-fetch-failure.txt`: unavailable guessed archive URL; no paper code was run in that attempt.
- `queue/scrucca2014-clustvarsel-crabs-bic.json`: preregistered value and tolerance.

## What would change the verdict

A run of the same original package and documented method in a historically appropriate, pinned dependency environment that produces a value within `0.01` of `-2609.777` would change this finding. The two current passes establish only that the claim did not reproduce with the recorded package versions and the explicit documented forward default.
