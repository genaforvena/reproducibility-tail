# Gillespie 2014 — poweRlaw Moby Dick discrete power law

Claim: Section 3.1 reports that `estimate_xmin` on the Moby Dick word-frequency data attains its minimum KS distance at `xmin=7`, with paper value `0.008253` and registered absolute tolerance `0.0000005`.

Result: the authors' unchanged poweRlaw 0.20.5 package returned `xmin=7` and KS distance `0.0082526339538436799`. A clean replay returned the same value. The absolute difference from the paper value is `0.0000003660461563`, within tolerance. Verdict: **reproduced**. Basis: **original**. G1, G3 and G5 pass.

The archive fetched from the registered CRAN URL matched SHA-256 `4e9018b69b0cc012d29fe952959e39e08c2c99c7f4dde245e762131c809d440f`. The sandbox had no R toolchain; micromamba installed R 4.5.3 and VGAM 1.1_14 from conda-forge, with exact package URLs recorded in `evidence/conda-lock.txt`. The original package installed without source changes. The exact rebuild and run command is `bash reports/gillespie2014-powerlaw-moby-xmin/recipe.sh`; all paper code ran only via `tools/sandbox.sh`. The original output and environment details are in `evidence/recipe-run.log` and `evidence/original-attempt.md`.
