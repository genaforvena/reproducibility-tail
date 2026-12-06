# SHEPPACK QSHEP2D reference rerun

## Claim

The archive's deterministic `QSHEP2_TEST` driver reports the maximum interpolation error ratio `RQ=EQ/EPS` as `1.00` for its fixed 36-node quadratic test and 10 by 10 evaluation grid. The registered absolute tolerance is `0.01`. This is a match to the archive's shipped reference output, not a paper-text value.

## Result

**Could not reproduce under these conditions.** The author's driver printed `RQ=1.50` in both runs, which differs from the reference by `0.50` and exceeds the registered tolerance by `0.49`.

The first successful run used the archive's documented `make test_qshep2d` target, the Makefile's `-std=f95 -pedantic -Wall -fbounds-check` flags and GNU Fortran 16.2.0. A fresh build with `-O2` added printed the same result. Both ended with `Normal end of execution.` No author source was modified. The default Makefile compiler `g95` was unavailable; the README explicitly instructs users to select a local Fortran 95 compiler, so the registered code was run with the pinned GNU Fortran toolchain.

## Evidence

- Archive and source hashes match the queue registration: `evidence/fetch-and-inspect.log`.
- Shipped reference bytes and checksum: `evidence/reference-output.txt`.
- Initial default compiler failure (`g95` missing): `evidence/original-attempt-1.log`.
- Successful documented Makefile run and full output: `evidence/run-gnu-fortran-16.2.0.log`.
- Independent clean build with `-O2`, same `RQ=1.50`: `evidence/run-gnu-fortran-16.2.0-O2.log`.
- Toolchain package and compiler checks: `evidence/toolchain-fetch.log` and `evidence/toolchain-check.log`.
- Rebuild recipe and its two from-empty executions: `recipe.sh`, `evidence/recipe-run-1.log`, and `evidence/recipe-run-2.log`.

The difference is consistent with a small floating-point/platform sensitivity in the reference ratio, but these two runs do not establish the historical compiler or hardware cause. The recorded cause is `numerical-discrepancy`; no stronger causal claim is made.
