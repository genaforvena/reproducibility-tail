# Bartolucci 2012 MultiLCIRT: NAEP final clustering LR statistic

**Verdict: blocked.** No claim value was observed; `ours` stays null. The authors' unmodified package installed and the registered call began, but it had not completed within the registered 10 CPU minute estimate. I stopped the sandbox at 594.3 CPU seconds to stay inside that estimate. This is a cost-limit observation, not a numerical mismatch.

## Claim

The frozen queue entry registers the Section 5.1, Table 3, step h=11 height from the final NAEP item-clustering aggregation: 45.408 with absolute tolerance 0.0005. The call uses `k=4`, `link=1` on the package's bundled 1510-by-12 NAEP data. No parameter or tolerance was changed.

## Original artifact attempt

The CRAN archive `MultiLCIRT_2.0.tar.gz` was fetched through `tools/sandbox.sh --fetch` and matched the registered SHA-256 `6840bab855e58478d79ca890b6b2312ee7649661183088264f721f5bb629d177`. Its `DESCRIPTION` declares `MASS`; `man/class_item.Rd` documents the NAEP example (`data(naep)`, `aggr_data`, `class_item(..., k=4, link=1)`). The unchanged package installed under conda-forge R 4.5.3, MASS and GNU compilers. The driver in `impl/run.R` follows that documented example and reads `height[11]`.

The original driver entered the optimizer and emitted iterative likelihood progress. It had not printed a value after 594.3 CPU seconds in transient scope `run-u8167786.scope`; I stopped that scope before the 600-second estimate was exceeded. The shell returned 143 (`Terminated`). No completed call, second pass, or numerical comparison exists. See `evidence/recipe-run.log`.

## Next action

The canonical recipe caps the wall time of each sandbox step; combined, the caps allow at most 540 CPU seconds at the sandbox's 200% quota. A timed-out class-item fit records blocked and leaves the value UNKNOWN. Revisit only under a newly registered cost estimate that covers a full call and an independent replay. The next unclaimed entry is Gillespie 2014.
