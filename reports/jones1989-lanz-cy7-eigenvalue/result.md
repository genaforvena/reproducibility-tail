# LANZ CY7 test 1 eigenvalue

**Verdict: blocked.** Basis: `patched` (GNU Fortran was installed in the sandbox and a compiler alias and compatibility flags were tried). No test executable ran and no eigenvalue was produced, so this is not a numerical mismatch.

## Claim

- Quantity: the eigenvalue nearest shift 0 for LANZ test 1 on the included CY7 stiffness and diagonal mass matrices.
- Shipped reference: `168953.6194323313`, from `matrices/out1`; registered absolute tolerance: `20.0`.
- Our value: none.
- The reference bytes match the registered SHA-256 `38e79f514cf208f2083809016ae577b43386dafb75c1de0d6954ff8007449336`. The two archive hashes also match the queue entry.

## Original artifact attempt (G1)

The authors' `documents/install.doc` says that the two target-install archives are unpacked into one LANZ tree and built with `make sun4`. The exact registered archives were unpacked together and that command was attempted unchanged. It failed because `f77` was not present (`evidence/original-attempt-build.log`).

As required for a missing Fortran toolchain, GNU Fortran 16.2.0-7 was installed inside the sandbox. The retry using an `f77` alias reached the link step for the authors' `MAX` source translator, which failed on undefined external symbols `iargc_`, `getarg_` and `lnblnk_` (`evidence/gnu-build-with-f77.log`). Adding `-fall-intrinsics -std=legacy` failed on the same symbols (`evidence/gnu-build-legacy-flags.log`). The sandbox recipe reproduces these attempts from the pinned archives and records its full output in `evidence/recipe-run.log`.

A separate experiment wrote a small Fortran ABI shim for those command-line helpers. Its source and interrupted build log are retained as `evidence/abandoned-abi-shim.f90` and `evidence/gnu-build-with-abi-shim.log`. The build produced no additional output while remaining at the translator link command, so it was stopped before any executable or test output appeared. This experiment is not part of the recipe or a claim that the shim is valid.

## Command and environment

Run command: `bash reports/jones1989-lanz-cy7-eigenvalue/recipe.sh`. All archive extraction, toolchain installation, builds and the stopped compatibility experiment ran through `tools/sandbox.sh`. The recipe uses Netlib archives pinned by SHA-256 and GNU Fortran from conda-forge, version `16.2.0-7` (`evidence/gfortran-version.txt`). It stopped during the historical source translator build, before the authors' test 1 could be run. No paper source, registered claim or tolerance was edited.

## What would change the verdict

A compatible Fortran runtime or documented compiler path that links the package's translator and runs the authors' CY7 test 1 would allow comparison with the registered tolerance. The available GNU Fortran build attempts are not evidence that the registered eigenvalue is wrong.
