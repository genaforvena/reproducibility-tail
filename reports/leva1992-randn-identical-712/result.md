# Algorithm 712: RANDN and RANDN0 equality

## Verdict

**Reproduced** — the Netlib TOMS 712 reference driver expects the two routines to produce identical values for 100 normal deviates from the same fixed uniform table. The registered mismatch count is 0 with absolute tolerance 0; RTEST reported identical results and the recipe emitted `VALUE unequal output pairs 0`.

## Method and basis

The claim is the artifact reference encoded by the authors' RTEST driver in the Netlib TOMS 712 archive. The archive SHA-256 is `fd8c8d1ddd497330ac1729a438f2f6aa04a85eec49a64b1349a23d4e2f2a4f3c`.

G1 tried the archive source as delivered. Its extensionless filename first failed compiler language detection; retrying with explicit fixed-form Fortran exposed the underlying failure: the file defines global function `RANDN` twice (lines 60 and 210), which gfortran rejects. Both attempts are in [original-attempt.log](evidence/original-attempt.log). I then copied archive lines 1–197 byte-for-byte; this range contains the complete RTEST program and its RANDN, RANDN0 and RANDU routines, and omits the duplicate trailing RANDN definition. `verify_sources.py record` verified the range and classified the patch as `extraction`: one file added, none modified or removed, and no build-tool changes. The extraction manifests, record, and [source range](evidence/source-range.f) are preserved.

## Command and environment

Run `bash reports/leva1992-randn-identical-712/recipe.sh`. It fetches and checks the archive, builds and runs only inside `tools/sandbox.sh`, extracts the recorded range, and emits the parsed result. The build command is `gfortran -o rtest 712.f`.

Environment pins: micromamba 2.10.0; conda-forge gfortran 16.2.0 (`gcc 16.2.0-7`). The recipe checks both versions. Fetch details and compiler identity are in [fetch.log](evidence/fetch.log); the authors' comparison output is in [run.log](evidence/run.log).

## Replay evidence

Two successive clean runs from empty scratch at 16:40:51Z and 16:42:07Z both emitted `VALUE unequal output pairs 0` and agreed with the record. Earlier successful clean runs also agreed. Two intervening clean attempts stopped before producing a value due to a recipe quoting error in the micromamba version check; both `not-run` logs remain recorded in `result.json`. The quoting was corrected and the current recipe passed twice from empty scratch.
