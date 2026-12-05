# Arnold et al. iotools DepDelay coefficient

**Verdict: blocked pending the full calculation.** The registered scope mismatch is resolved; the coefficient remains unknown (`ours = null`).

## Claim

The corrected queue registers Section 2's printed DepDelay coefficient, `0.9329374752`, with absolute tolerance `5e-11`, for the 1988–2008 airline files. The paper's example uses that same scope. The previous report stopped before processing data because the queue had included 1987; scout corrected the queue in commit `f10c9dd`.

## Original artifact

The registered iotools 0.1-12 archive hash matches the queue. R was missing on the host, so the authors' source package was compiled and loaded inside the sandbox with R 4.4.3. The archive has no separate benchmark driver. The original attempt and exact commands are preserved in `evidence/attempts.md` and `original-attempt.log`; no airline data or coefficient was produced.

## Remaining work

Run the full 1988–2008 chunked normal-equation calculation in the sandbox and replace the diagnostic recipe with a replayable recipe that emits `VALUE ols_depdelay_coefficient <number>`. The scout's cost estimate is 45 CPU minutes. Until that run and a clean replay are recorded, the value and verdict remain unknown.

## Evidence

Environment pins are in `evidence/environment-explicit.txt`; the paper PDF and registered source archive are preserved in this report. Section 2's scope and printed coefficient are visible on PDF page 5. All paper-related execution to date ran through `tools/sandbox.sh`.
