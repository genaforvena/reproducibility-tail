# SCHEDULE: Sequent `xeig` residual

**Verdict: blocked.** Basis: `patched` (a GNU Fortran compatibility build was attempted). The registered residual was not produced, so this is not a reproduction or a numerical mismatch.

## Claim

- Quantity: residual for the updated eigenvalues and eigenvectors in the n=100 “twos on diagonal” test.
- Archive reference: `3.55342003405926e-15` (printed as `3.55342003405926E-015`).
- Registered absolute tolerance: `1e-12`.
- Our value: none.
- Reference bytes: `evidence/oldtest`, SHA-256 `6de0d11438d9fc8aaeb5fd01cc459b8c3e6057485e51da67ff56de9358059e06`, copied from the verified Netlib archive (SHA-256 `aa76b929528f1378cafd1d475e05f29cdcaf352ca6fcd6e5904e58069e8de7b1`).

## Original attempt (G1)

The archive was fetched from `https://netlib.org/sequent/schedule` and matched the registered SHA-256. Its own README prescribes `make xeig; xeig`; the archived `makefile` invokes the Sequent `fortran` compiler with `-mp`. The first build attempt failed because `fortran` is not installed (`evidence/original-attempt-build.log`).

Following the method contract, GNU Fortran 16.2.0 was installed in the sandbox and the archive was retried with a temporary wrapper that removes only the unsupported `-mp` option. Compilation then failed on the Sequent compiler directives `$STDUNIT` and `$ALIGNWARN` at the start of `ftsubs.f` (`evidence/gnu-fortran-attempt.log`, `evidence/gnu-directives-attempt.log`). A disposable compatibility copy with those directive lines removed reached the C scheduler but failed on its `shared struct` declaration (`evidence/gnu-source-compat-attempt.log`, `evidence/gnu-c89-retry.log`). The archive describes this C module as the scheduler for its spawned workers; `shared` is part of that execution model. No binary ran and no output value was obtained.

These observations establish that the available compiler cannot build this archive without a Sequent-compatible parallel runtime. They do not establish that the registered residual is wrong. The shell archive, original `oldtest`, exact attempt logs, and compiler version are kept in `evidence/`.

The first recipe invocation exposed a wrong sandbox wrapper path and produced no paper build attempt; it was corrected and retained as `evidence/recipe-run-setup-failure.log`. The corrected recipe completed the documented and GNU compiler attempts; its output is in `evidence/recipe-run.log`.

## Commands and environment

The exact sandbox commands are in `recipe.sh`. All archive extraction and build attempts ran through `tools/sandbox.sh`; the source-compatibility experiment used disposable files under `/work/gnu` only. GNU Fortran was conda-forge GCC 16.2.0-7. The downloaded archive is pinned by SHA-256 in the recipe. No paper source or claim tolerance was changed.

## What would change the verdict

A Sequent-compatible compiler/runtime or a documented compatible build path that runs the authors' archived `xeig` example and produces its residual would allow comparison with the registered tolerance. The available GNU compiler alone is not that evidence.
