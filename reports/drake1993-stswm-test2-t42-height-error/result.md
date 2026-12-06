# drake1993-stswm-test2-t42-height-error: result

**Claim.** Drake (1993), Table 1, Spectral T42, Y-MP, one processor: normalized `l2(h)` accuracy `1e-10`; registered absolute tolerance `5e-11`.

**Our value.** `1.281415471e-11` at step 480 / 120.00 hours in both successful passes. The absolute difference is `8.718584529e-11`, above the registered tolerance.

**Verdict.** not-reproduced (cause: numerical-discrepancy). **Basis:** patched (build-only).

**Original attempt (G1).** The authors' make route invokes `f77`, absent from this environment; it stopped compiling `advect.f`. Log: `evidence/original-attempt.log`. GNU Fortran 16.2.0 was installed in sandbox scratch and the authors' source built with compatibility flags and the archive's dummy graphics and NetCDF objects.

**Build-only patch (G2).** The workaround supplies compiler flags and make variables only; no source files were changed before or during build. `manifest.pre`, `manifest.mid`, and `manifest.post` are recorded by `tools/verify_sources.py record` from the exact recipe. The recipe's two successful build commands are the authors' makefile with `-O2`, then with `-O2 -fno-align-commons`.

**Confirmation.** Both successful five-day runs used the pinned GNU Fortran 16.2.0 build and returned the same error. A separate `-O0` run stopped after 10 steps / 2.5 hours with impossible workspace usage values; it is retained as an incomplete failed attempt and does not support the verdict.

**Exact command.** `bash reports/drake1993-stswm-test2-t42-height-error/recipe.sh` prints one `VALUE T42_case2_normalized_l2_height_error ...` line per successful pass. A clean recipe replay produced the same two values; transcript: `evidence/recipe-replay.log`.

**Environment pins.** STSWM v2.0 archive SHA-256 `385b001d0b116f86026e8df9f8c27f7749ed0533231c8b42541b1b8e2af2d9f1`; micromamba 2.10.0 archive SHA-256 `9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b`; GNU Fortran `16.2.0` (`gfortran_linux-64` build `hf502a2e_4`), with `-O2 -fdefault-real-8 -fno-range-check -std=legacy -ffixed-line-length-none -fallow-argument-mismatch`; second pass adds `-fno-align-commons`. Runs used the sandbox defaults (3 GiB memory, 200% CPU, one-hour wall cap), no network.

**Evidence.** Full stdout/stderr and build logs are under `evidence/`; paper value and metric definition are in `evidence/paper-check.log`.
