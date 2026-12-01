# bach1969-crf-365: result

**Verdict: reproduced.** Basis: **patched (build-only)**.

## Claim

The claim is the real component of TEST01's final estimate ZE for `F(z)=z+1`, using the inputs shipped with TOMS 365. The archived reference prints `-0.999964`; the registered absolute tolerance is `1e-6`. The exact root is not the claim.

## Our value

Pass 1 printed `-0.999964`; the clean replay also printed `-0.999964`. Both match the registered value. The driver also printed a second test. Its unclaimed TEST02 final deviation differs from `res` (`0.892580E-04` versus `0.892002E-04`); the difference is preserved in `evidence/reference-diff.txt` and does not change the registered TEST01 claim.

## Basis and original attempt

The first sandboxed Makefile attempt stopped because the default `f77` command was absent. Following G1, GNU Fortran 16.2.0 was installed in scratch using micromamba and the Makefile was retried with `F77` set. That retry compiled `driver.f`, then stopped because the Makefile expects `src.f` beside the driver while the archive stores it under `../Src/`. The source-preserving build command compiled the driver with `../Src/src.f` and ran both tests. The three source manifests show no source or build-configuration changes before or after the build, so the basis is patched (build-only).

The archive and reference are from `https://netlib.org/toms/365.gz`, SHA-256 `ddee5e89d632444d0068c977110c20343e08180a8f378639da3d24ca182e93f6`. The available files contain ACM/Netlib attribution but no explicit license terms; no external data is used. The article text was not read.

## Exact command and environment

    bash reports/bach1969-crf-365/recipe.sh

The recipe verifies the archive hash, installs `gfortran_linux-64=16.2.0` from conda-forge in scratch, extracts and builds inside `tools/sandbox.sh`, compares source manifests, and prints one `VALUE` line. The paper's Fortran source is unchanged. The replay at 2026-12-01T07:44:42Z rebuilt from empty scratch in 54 seconds and agreed with pass 1.

## Evidence

`reports/bach1969-crf-365/evidence/` contains the source archive, shipped reference, failed original attempts, compiler installation and build logs, output/reference diff, toolchain version, pre/mid/post source manifests, recipe output, and clean replay log (`replay-2026-12-01T074442Z.txt`). `attempt-notes.txt` records the corrected recipe and verification probes.
