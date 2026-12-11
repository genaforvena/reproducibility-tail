# chase1969-filon-quadrature-353-corrected: result

**Verdict: reproduced.** Basis: **patched (build-only).**

## Claim

The claim is FSER1's approximate quadrature value for the shipped driver's first case, `F(X)=1`, `M=1`. The archive's `res` prints `-0.428771E-07`, registered as `-4.28771e-08` with absolute tolerance `5e-14`. This is the Netlib artifact's reference output, not a value attributed to the 1969 article.

## Our value

The driver printed `-0.428771E-07` in two clean recipe runs and a clean replay. Each matches the registered value. The replay at `2026-12-01T17:14:08Z` completed in 58 seconds and agreed with the report.

## Basis and original attempts

The authors' Makefile was tried first inside the sandbox. Its default `f77` command was absent. The preserved first-attempt log and toolchain record show GNU Fortran 16.2.0 was present without the `f77` alias. Following G1, the recipe installed GNU Fortran 13.2.0 and `make` in scratch using micromamba. The Makefile retry compiled `driver.f` and then failed because it expects `src.f` beside the driver, while the archive stores that file in `../Src/`.

The source-preserving fallback compiled the authors' unchanged files with:

```sh
/work/bin/micromamba run -p /work/fortran x86_64-conda-linux-gnu-gfortran -o driver driver.f ../Src/src.f
```

It then ran the shipped driver. The pre, mid and post source manifests compare three source/build files and show no added, removed or modified bytes, so the patch is build-only. The failure logs are retained in `evidence/original-attempt.txt` and `evidence/make-retry.txt`.

## Command and environment

Run the complete reproduction with:

```sh
bash reports/chase1969-filon-quadrature-353-corrected/recipe.sh
```

The recipe fetches and verifies `353.gz` (SHA-256 `a69ff94a77bb13dcf27a63f3b5a82ceb6a69aa8b9f29d63e9ea7dc9caa521ec0`), installs `gfortran_linux-64=13.2.0` from conda-forge, and keeps the resolved package URLs in `evidence/environment.lock`. The observed tool versions are in `evidence/micromamba-version.txt` and `evidence/toolchain-version.txt`. All paper code runs through `tools/sandbox.sh`.

## Evidence

`evidence/` contains the fetched archive, shipped reference, failed Makefile attempts (including the recovered first-attempt trace and compiler version), recipe output, package lock, tool versions, source manifests, and clean replay log. The replay log is `evidence/replay-2026-12-01T171408Z.log`; the supplementary traces are `archive-inspection.log`, `direct-build-run.log`, `original-attempt-1.log`, `toolchain-fetch-and-original-attempt.log`, and `toolchain.txt`.
