# Fop et al. (2017): blocked pending a safe rerun

## Registered claim

Table 1, proposed Swap-stepwise variable selection row: BIC for the three-class model on the 11 selected low back pain criteria is `-3946.31`, with absolute tolerance `0.005` and registered seed `1`.

## Attempt and disposition

The authors' registered R package and supplementary analysis were run in `tools/sandbox.sh` under the registered seed. The original implementation reached its first variable-removal step, accepting removal of Criterion5 with BIC difference `134.1584`, but the run was interrupted when the spare-drive floor fell below 60 GiB. It produced no final selected model or BIC. The fresh floor observation on 2026-12-07 is still RED (`57.2GiB`, floor `60GiB`), so retrying is unsafe. This is an infrastructure block; it does not establish a result about the paper's method.

**Verdict: blocked.** No value is recorded. Basis is undetermined because the authors' original analysis has not completed. The logged attempt is preserved at `reports/fop2017-lcavarsel-lowbackpain-bic/evidence/original.log`; its environment, source recovery, and exact execution context are documented in `evidence/original-attempt.md`.

## Next action

When `python3 checks/disk-floor.py` reports at least `62.3GiB` free, rebuild the pinned sandbox environment and rerun `impl/original_run.R` with seed 1. Keep the registered claim unchanged. If the run still cannot complete within the 900-second sandbox cap, preserve that log and diagnose runtime before deciding whether a bounded continuation is possible.
