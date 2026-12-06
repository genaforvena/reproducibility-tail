# CAREX example 16 result

## Claim and outcome

The pre-registered claim checks the first diagonal entry X(1,1) of CAREX example 16, selected by the authors' `carex16.d`, against the authors' shipped `carex16.r` reference. Both print `0.3793`; the registered absolute tolerance is `0.00005`. The result is **reproduced**, with basis **patched** (build-only).

The archive hash matched registration: `df5738c41dadd173fbf28dd3323bada65824cb783eaa4baae38ec864f7532e44`. The reference file hash is `97e9cf849466a9901de2a80b96051eccfef6c031b0aac8c9a3419e227843ae39`; its preserved bytes are in `evidence/reference-output.txt`.

## Original attempt and build-only repair

The README documents `make example` in `EXAMPLES`, followed by `carex < carex16.d`. The unchanged sample Makefile uses `f77` and hard-codes `/usr/global/lib/blas.a` and `/usr/global/lib/lapack.a`. The original command failed before compilation because `f77` was unavailable. Installing GNU Fortran did not provide that alias; the retry failed the same way. Both logs are preserved as `evidence/original-make.log` and `evidence/original-make-after-toolchain.log`.

The successful build used the authors' Makefile and source files unchanged. The recipe creates a scratch-only `f77` alias to the pinned conda-forge compiler and supplies compatibility flags plus the environment's BLAS/LAPACK library paths. `tools/verify_sources.py record` classified this as `build-only`: 13 source/build files compared, with no pre-build source differences and no build-tool rewrites. Manifests are `evidence/manifest.pre`, `manifest.mid`, and `manifest.post`.

## Command and environment

Rebuild and rerun with:

```sh
reports/benner1995-carex16-x11/recipe.sh
```

The recipe fetches the registered Netlib archive and checks its SHA-256, installs the explicit Linux-64 conda-forge environment in the paper's scratch directory, builds with:

```sh
make example FFLAGS="-O2 -fallow-argument-mismatch" BLAS=/work/env/lib/libblas.so LAPACK=/work/env/lib/liblapack.so
```

It runs `./carex < carex16.d` twice and emits `VALUE CARE example 16 X(1,1) 0.3793`. The recipe run log and both full outputs are in `evidence/recipe-run.log`, `evidence/pass1-stdout.txt`, and `evidence/pass2-stdout.txt`. Compiler and dependency pins are recorded in `evidence/env-linux-64.lock`; the micromamba bootstrap hash and package list are in `evidence/toolchain-lock.txt`.

The source code ran only through `tools/sandbox.sh`; the sandbox has a read-only root, no network after fetch, and scratch under `/mnt/mishe-scratch/reproducibility-tail/benner1995-carex16-x11`. G3 is confirmed by the two identical executions from the recipe. G5 remains `na` pending a scheduled independent clean replay.
