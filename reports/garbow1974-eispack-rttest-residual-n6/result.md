# EISPACK order-6 TQL2 residual

## Claim

The registered claim is the first order-6 real-tridiagonal test row's TQL2 normalized residual performance statistic. Its value is **0.086**, taken from the authors' shipped Netlib `ex/rt.d` output. This is an artifact-reference claim, not a value checked against the paper text. The registered absolute tolerance is **0.0005**.

## Result

The authors' Fortran driver and EISPACK routines ran in the sandbox. The same row printed a TQL2 error flag of zero and a residual statistic of **0.041**. The absolute difference from the reference is **0.045**, or 90 times the registered tolerance. Two clean recipe runs produced the same full output hash and value. A separate `-O0` run matched the `-O2` run.

**Could not reproduce under these conditions** (`not-reproduced`, cause: `numerical-discrepancy`; basis: `original`). The source of the numerical difference is not established. The registered claim and tolerance remain unchanged, and no source, input or seed was modified.

| value | reference | tolerance | ours | absolute difference | verdict |
|---|---:|---:|---:|---:|---|
| EISPACK TQL2 residual statistic, order 6 | 0.086 | 0.0005 | 0.041 | 0.045 | not reproduced |

## Run and environment

Command: `reports/garbow1974-eispack-rttest-residual-n6/recipe.sh`. It fetches the published Netlib EISPACK library, the authors' `rttest.f`, `FILE39`, `FILE40`, and `rt.d` during the sandbox `--fetch` step. It installs micromamba 2.10.0 and conda-forge GNU Fortran package `gfortran_linux-64=16.2.0=hf502a2e_4`; it then compiles and runs the unmodified driver with networking disabled:

```sh
x86_64-conda-linux-gnu-gfortran -std=legacy -fallow-argument-mismatch -fno-automatic -O2 *.f -o rttest
./rttest
```

The queue records the authors' driver hash `89b4ff75445580778db395c6598577de4a4e9e1ec87b77ec824a88fe6c49ec09` and reference hash `ad651c9e7486ad73200f4c2e7b5d77b91d3ab1ff203af9297c079cbf07b9c602`; the recipe verifies both. Compiler and transitive package pins are in `evidence/toolchain-pins.txt`. Fetched Fortran source hashes are in `evidence/recipe-source-sha256.txt`.

The two clean recipe logs are `evidence/recipe-run-1.log` and `evidence/recipe-run-2.log`. Full driver output and compiler output are retained in `evidence/run-clean.log` and `evidence/build-clean.log`; the separate `-O0` pass is in `evidence/run-o0.log`. Earlier setup failures and the successful original run are described in `evidence/original-attempt-01.log`.

## Gate record

- G1 pass: the authors' original driver and routines ran after the sandbox received the missing compiler and published helper routines.
- G2 not applicable: no source patch or reimplementation was made.
- G3 pass: two clean recipe runs returned 0.041 with identical complete output hashes.
- G5 not applicable: clean replay scheduling applies to reproduced results.
- G6 pass: the second compiler-settings pass confirmed the discrepancy.
