# FISHPACK HW3CRT example

- **Claim:** the Netlib driver’s shipped CDC 7600 maximum discretization error is `9.64802e-03` (absolute tolerance `5e-8`).
- **Value:** the untouched driver reported `IERROR=0`, `0.96480E-02` (`9.64800e-03`), a difference of `2e-8`.
- **Verdict:** reproduced; basis `original`.
- **Command:** `./reports/adams1980-fishpack-hw3crt-error/recipe.sh`; it rebuilds and runs twice in `tools/sandbox.sh`. The clean recipe run printed `VALUE HW3CRT example maximum discretization error 0.00964800` for both passes.
- **Environment:** GNU Fortran 16.2.0 from the explicit conda-forge lock in `evidence/environment.explicit.txt`; `-std=legacy -O0`.
- **Source:** original Netlib driver, solver, and required FISHPACK/FFTPACK routines are pinned in `evidence/netlib-sources.tar.gz`; the registered driver and solver hashes match the queue entry. The compiler lock and source archive hashes are recorded in the evidence.
- **Evidence:** the initial missing-dependency linker failure and successful original run are retained under `evidence/`. The first recipe attempt exposed a malformed explicit lock header; `recipe-fetch-failure.log` records the failure, and the recipe now converts only that header in scratch before installing the unchanged pinned package URLs. `recipe-run.log` preserves the successful recipe output.
