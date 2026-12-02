# CHAPLIN H(0,1,0,-1; 0.5)

## Verdict

**Reproduced** with basis **patched (build-only)**. The registered paper value is `0.077856141848313908`; the authors' library returned `0.0778561418483139089` for the real part. The absolute difference is about `9e-19`, within the registered `1e-13` tolerance.

## Claim and source

The claim is the real part of `H(0,1,0,-1; z)` at `z=0.5`, arXiv:1106.5739v1, Section 5.3, Table 2, PDF page 20. The queue entry and tolerance were not changed. The authors' CPC archive was retrieved from Mendeley Data v1; the inner `aetc_v1_0.tar.gz` SHA-256 is `85b5854b9e5409442e2d1d7de548a763e59559fe0155b006beb818c1cc08de24`, matching the registration.

## Attempts and method

The first documented command `./configure --prefix=/work/install` failed with `Permission denied`: the shipped `configure` file is not executable. An initial `sh ./configure` also showed that the sandbox root had no Fortran compiler. Following the method contract, GNU Fortran was installed inside the `--fetch` sandbox from the pinned explicit environment. The unmodified author configure script then ran as `sh ./configure --prefix=/work/install`, with `F77` and `FC` set to the installed `x86_64-conda-linux-gnu-gfortran` compiler. The authors' `make` and `make install` completed.

This invocation workaround is classified as a build-only patch. `tools/verify_sources.py` compared 32 source/build files: pre and mid were identical, with zero modified, removed, or added author files. The authors' build tool generated `Makefile` and `config.h` between mid and post. The three recorded manifests and build commands are in `evidence/manifest.{pre,mid,post}` and `result.json`.

The authors' CPC sample program, `chaplintest.f`, completed and printed 720 HPL values. The separate small driver in `impl/claim.f` calls the documented `HPL4` interface for the registered indices and argument. Two evaluations both printed `7.78561418483139089E-02`.

## Reproduction recipe and environment

Run `bash reports/buehler2014-chaplin-aetc/recipe.sh`. It downloads the public CPC dataset only in `tools/sandbox.sh --fetch`, checks the registered archive hash, installs the pinned toolchain in the fetch sandbox, builds and runs in `tools/sandbox.sh`, prints the required `VALUE hpl4_real <number>` line, and regenerates the source manifests.

Environment pins: micromamba 2.10.0 (`evidence/micromamba`, SHA-256 `701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd`); explicit conda-forge Linux-64 environment (`evidence/environment.explicit.txt`, SHA-256 `534454f955577a5e1983a8f2b411bd2672ba1f8fff26cc1271581a85e6681b75`), including GNU Fortran 16.2.0. Build commands were `sh ./configure --prefix=/work/install`, `make -j2`, and `make install`, all inside the sandbox. The failed original attempt is retained at `evidence/original-attempt.log`; the successful sample run and full recipe output are in `evidence/original-test.log` and `evidence/recipe-run.log`.

A clean replay on 2026-12-02T17:27:32Z rebuilt the result from scratch and agreed with the recorded value; see `evidence/replay-2026-12-02T172732Z.log`.
