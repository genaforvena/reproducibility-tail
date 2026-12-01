# Algorithm 752: SRFPACK

**Claim:** The authors’ shipped `RES` reports a maximum interpolation error of 0.051644452 for the ZGRADG/GETSIG test, with registered absolute tolerance 0.0005.

**Our value:** 0.051644452 (difference 0; reproduced).

**Verdict:** reproduced. **Basis:** original. The claim is the authors’ shipped test output, not a number from the unread ACM article body.

## Run

The registered SRFPACK archive (SHA-256 `8498c5eed29ae3b10033d5fd1a998d4c8dc93b88b0068e25249d40b51af08ae0`) and the needed Netlib TRIPACK archive (SHA-256 `d0ffe23c752698fc288affdba3efd2e4745661d4dee3fbdf277f2c04b33e436c`) were fetched and hash checked during the sandbox fetch step. The first `f77` build attempt failed because the compiler alias was absent. GNU Fortran 16.2.0 was installed in scratch as required by G1; the unchanged authors’ driver, SRFPACK source and TRIPACK source then compiled and ran with no flags or source edits.

**Exact command:** `./reports/renka1996-srfpack-752/recipe.sh`. Its build command is `tools/sandbox.sh renka1996-srfpack-752 -- bash -lc 'set -euo pipefail; cd /work/source/Drivers/Fortran77/Sp; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -o /work/driver driver.f /work/source/Src/Fortran77/Sp/srfpack.f /work/tripack/Src/Fortran77/Sp/src.f; cd /work; ./driver'`.

The generated `RES` is byte-for-byte identical to the shipped `RES` (both SHA-256 `3a7f65e1e22d0596ab9da674c1d3917e48fd4698c5de2d072fe10e9b10f11882`). Three executions—an initial run and two clean recipe runs—printed the same value.

## Evidence and environment

The recipe pins GNU Fortran `gfortran_linux-64=16.2.0` and records micromamba 2.10.0. The archive, extracted reference output, computed output, initial failed compiler invocation, compiler install log and compiler version are under `evidence/`. The scratch run is disposable; `recipe.sh` rebuilds it from the two public archives.
