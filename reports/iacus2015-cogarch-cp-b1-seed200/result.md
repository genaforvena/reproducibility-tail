# iacus2015-cogarch-cp-b1-seed200: reproduced (basis original)

**Paper.** Iacus, Mercuri and Rroji (2015), “Estimation and Simulation of a COGARCH(p,q) model in the YUIMA project,” arXiv:1505.03914v1. The downloaded PDF SHA-256 is `3c5b31c8f6d877889ff7c0c8e7350b73129be154d8df203a8d240329a5ef9bd6`.

**Claim (registered by scout, not edited).** Section 6.1, the coefficient table from `summary(res.cp)`: the seed-200 compound-Poisson COGARCH(1,1) estimate of `b1` is `0.06783324`, with absolute tolerance `0.0001`.

**Our value.** The authors’ Section 6.1 code returned `0.0678471897079`; absolute difference `0.0000139497079`, within tolerance.

**Verdict.** Reproduced. **Basis:** original. The registered CRAN source archive `yuima_1.0.71.tar.gz` matched SHA-256 `2e02e02fc2f80942d40ff40bc43217de34af36f5f1595a058f06d34de5410b2b`. Its unmodified package installed and loaded successfully; the paper’s code ran with the published parameters and seed. The first run log is `evidence/original-example.log`; the package installation log is `evidence/original-install.log`.

**Environment pins.** R 4.2.3, `yuima` 1.0.71, and the complete conda-forge explicit package URL lock in `evidence/environment-explicit.txt` (micromamba 2.10.0). The run used `tools/sandbox.sh` with 3 GiB memory, a 600-second wall cap, and network disabled after fetching. The recipe reconstructs the pinned environment and runs the paper’s Section 6.1 commands.

**Replay evidence and limitation.** A clean recipe run rebuilt the pinned environment, installed the source, and produced the same numeric value, `0.0678471897079`. The replay was recorded as CHANGED because the recipe initially printed the value under the short label `b1`, while the replay contract requires the exact registered name `COGARCH(1,1) compound-Poisson b1 estimate`. The replay log is `evidence/replay-2026-12-05T092352Z.log`; two earlier recipe failures are retained in the `replay-not-run-*` logs. The recipe now prints the registered name. The CHANGED G5 observation is preserved and this result is not replayed again.

**Command.** `reports/iacus2015-cogarch-cp-b1-seed200/recipe.sh` fetches the registered package, installs it in the sandbox, then runs the paper example and prints `VALUE b1 <number>`.
