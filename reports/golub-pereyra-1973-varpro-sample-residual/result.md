# VARPRO sample residual

**Claim.** Netlib's shipped 33-observation VARPRO sample reports a final residual norm of `0.007392493` (absolute tolerance `5e-10`). The registered claim and tolerance were not changed.

**Result.** Reproduced: `0.007392493`. The basis is **patched** because the authors' source required a build-flag workaround with GNU Fortran 16.2.0. `-fno-automatic` leaves source bytes unchanged and gives the old Fortran routines static local storage.

**Original attempt.** The source and driver compiled without that flag but stopped before completing the claim, after printing `0.07012746`, with `ERROR -- CONSTANT COLUMN 1 MUST BE COMPUTED ONLY WHEN ISEL = 1.` A clean `-O0` attempt segfaulted. With `-fno-automatic`, two clean `-O2` builds completed and agreed with the registered output. See `evidence/run-original.txt`, `evidence/run-pass1.txt`, and `evidence/run-pass2.txt`. The `-O0` segfault and the separate successful static-storage check are retained in `evidence/sensitivity-o0.log` and `evidence/run-static.txt`.

**Rebuild.** Run `reports/golub-pereyra-1973-varpro-sample-residual/recipe.sh`. It fetches the four pinned Netlib files, checks their hashes, installs GNU Fortran 16.2.0 through micromamba inside the sandbox, then builds and runs twice. The exact source manifests and build-only patch record are kept under `evidence/`.
