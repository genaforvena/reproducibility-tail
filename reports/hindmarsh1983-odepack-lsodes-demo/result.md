# ODEPACK DLSODES demonstration

## Claim

The Netlib DLSODES demonstration solves the shipped nine-equation sparse linear ODE system with `mf=10`. Its sample output reports the first component at `t=1` as `0.668730E+00`. The registered absolute tolerance is `5e-7`.

## Result

- Paper/reference value: `0.668730`
- Rerun value: `0.668730`
- Verdict: **reproduced**
- Basis: **patched** — the authors' combined file contains both fixed-form Fortran source and sample output. The original default-mode build failed on legacy mixed argument types. I extracted the DLSODES program verbatim from lines 614–856 and built it with gfortran's legacy mode.

Three clean recipe executions produced the same value. The DLSODES demonstration reports zero errors. The source manifest record classifies the change as `extraction`: 6,309 source files compared, no source files modified or removed, and one extracted file added.

## Reproduction

Run from the repository root:

```sh
bash reports/hindmarsh1983-odepack-lsodes-demo/recipe.sh
```

The recipe fetches Netlib source at the registered hashes and installs `gfortran_linux-64=16.2.0` with micromamba 2.10.0 inside the sandbox. It runs only the paper's code through `tools/sandbox.sh`. The recipe prints `VALUE DLSODES demo y(1) at t=1 0.668730E+00`.

## Evidence

- Registered source hash and fetched source hashes: `evidence/sources.sha256`
- Failed original attempt: `evidence/original-attempt.log` and `evidence/original-attempt.status`
- Extracted source bytes: `evidence/source-range.f`
- Pre, mid, and post source manifests and generated patch record: `evidence/manifest.*`, `evidence/patch-record.txt`
- Clean run outputs: `evidence/output-pass1.txt`, `evidence/output-pass2.txt`, `evidence/output.txt`
- Compiler and environment pins: `evidence/compiler.txt`, `evidence/environment.txt`
