# minpack-lmder1-example: reproduced (patched)

Paper: Garbow, Hillstrom and More, “Documentation for MINPACK subroutine LMDER1 (double precision version),” 1980.
Stack: Fortran 77. Field: numerics (nonlinear least squares).

## Claim

The manual's LMDER1 section 9 example reports a final Euclidean L2 residual norm of `0.9063596D-01` (`0.09063596`). The registered absolute tolerance is `5e-9`; the oracle is the shipped expected output in `file06`, not a paper-text table.

## Result

| value | paper | tolerance | ours | difference | verdict | basis |
|---|---:|---:|---:|---:|---|---|
| LMDER1 example final L2 residual norm | 0.09063596 | 5e-9 | 0.09063596 | 0 | reproduced | patched |

Both recipe runs printed `VALUE LMDER1 example final L2 residual norm 0.0906359600` and exit parameter 1.

## What was run

- Fetch in `tools/sandbox.sh --fetch`: Netlib `file06` and the seven required double-precision routines. SHA-256 values are pinned to the registered queue entry and checked in `evidence/fetch.log`.
- G1 original attempt: linking the MINPACK routines as shipped fails because they contain no program entry point (`undefined reference to main`). The failure is retained in `evidence/original-attempt.log`.
- Patch: `impl/extract_example.py` copies the manual's section 9 driver and FCN from lines 1436–1522, removing the manual's two printer-control columns and page heading. No numeric statement or algorithm code is changed. The resulting source is `evidence/example.f`.
- Build command in the sandbox: `gfortran -o lmder1-example example.f lmder1.f lmder.f lmpar.f qrfac.f qrsolv.f dpmpar.f enorm.f`.
- Run command in the sandbox: `./lmder1-example`.
- Recipe: `bash reports/minpack-lmder1-example/recipe.sh`.

## Environment and evidence

GNU Fortran 16.2.0 from conda-forge (`gfortran_linux-64`), default flags. The run is isolated by `tools/sandbox.sh`; network is enabled only during fetch. `evidence/pass1-recipe.log` and `pass2-recipe.log` contain the full two passes; corresponding stdout is in `pass1-run.log` and `pass2-run.log`. The exact manual bytes, extracted driver, source files, compiler version, failed original attempt, and earlier failed recipe experiments are kept under `evidence/`.

## Gates and limits

- G1: pass; the authors' routine sources were tried first, with the missing standalone driver diagnosed.
- G2: pass; the driver was mechanically transcribed from the paper's own manual example, and its parameters, observations, equations, and expected output were checked against section 9.
- G3: pass; two recipe runs agree at the printed reference value.
- G5: not yet replayed by the scheduled clean-replay duty.

This confirms the shipped MINPACK implementation on the manual's example and its own expected output. It does not compare the value to an external result in a paper text.
