# iacus2015-cogarch-cp-b1-seed200: reproduced (basis original)

**Paper.** Iacus, Mercuri and Rroji (2015), “Estimation and Simulation of a COGARCH(p,q) model in the YUIMA project,” arXiv:1505.03914v1. The downloaded PDF SHA-256 is `3c5b31c8f6d877889ff7c0c8e7350b73129be154d8df203a8d240329a5ef9bd6`.

**Claim (registered by scout, not edited).** Section 6.1, the coefficient table from `summary(res.cp)`: the seed-200 compound-Poisson COGARCH(1,1) estimate of `b1` is `0.06783324`, with absolute tolerance `0.0001`.

**Our value.** The authors’ Section 6.1 code returned `0.0678471897079`; absolute difference `0.0000139497079`, within tolerance.

**Verdict.** Reproduced. **Basis:** original. The registered CRAN source archive `yuima_1.0.71.tar.gz` matched SHA-256 `2e02e02fc2f80942d40ff40bc43217de34af36f5f1595a058f06d34de5410b2b`. Its unmodified package installed and loaded successfully; the paper’s code ran with the published parameters and seed. The first run log is `evidence/original-example.log`; the package installation log is `evidence/original-install.log`.

**Environment pins.** R 4.2.3, `yuima` 1.0.71, and the complete conda-forge explicit package URL lock in `evidence/environment-explicit.txt` (micromamba 2.10.0). The run used `tools/sandbox.sh` with 3 GiB memory, a 600-second wall cap, and network disabled after fetching. The recipe reconstructs the pinned environment and runs the paper’s Section 6.1 commands.

**Replay evidence.** The 2026-12-05 clean replay was recorded CHANGED because the recipe printed the value under `b1` instead of the registered claim name; that observation and the two earlier recipe failures remain in the replay history. After correcting the recipe label, a fresh clean replay rebuilt the pinned environment and emitted `VALUE COGARCH(1,1) compound-Poisson b1 estimate 6.78471897079e-02`. `tools/replay.py` recorded AGREES and G5 pass. Its log is `evidence/replay-2026-12-06T085556Z.log`.

**Command.** `reports/iacus2015-cogarch-cp-b1-seed200/recipe.sh` fetches the registered package, installs it in the sandbox, then runs the paper example and prints the registered claim name as its VALUE label.
