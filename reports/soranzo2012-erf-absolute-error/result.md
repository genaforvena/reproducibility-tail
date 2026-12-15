# Soranzo and Epure (2012): error function approximation

**Verdict: reproduced.** The reimplementation's maximum absolute error is within the registered tolerance of the paper's reported bound.

## Claim

The abstract and the theorem “Improving of Winitzki’s Approximation of erf,” Equation (1), report an absolute error bound of `2.27e-5` for `x >= 0`. The registered claim is the maximum absolute error, with absolute tolerance `5e-8`; both are unchanged from `queue/soranzo2012-erf-absolute-error.json` (queue commit `a2d01d8e3393ce373edb433aab985ea5c9e3a1a7`). The reimplementation found `2.2660637995497446e-5` at `x=0.800847906840279`, a difference of `3.9362004502554e-8`, within tolerance. The paper separately bounds the tail for `x > 4` by `<1e-5`.

## Original artifact attempt

The official arXiv v1 source archive was fetched in the sandbox before reimplementation. Its SHA-256 is `20c07edf5f0fab49cb0d6aaf2f68a39929016f48a733bbffae19d0a97b452db8`; it contains `WiniXArc4.tex` and `WinitzkiP.pdf`, with no executable author implementation. The original attempt is therefore `not-possible`; see `evidence/original-attempt.log`.

## Reimplementation and evidence

`impl/run.py` implements Equation (1) from the theorem's printed coefficients. It samples 40,001 points on `[0,4]` and refines each sampled local peak by golden-section search. Basis: `reimplemented`.

Exact report recipe command: `bash reports/soranzo2012-erf-absolute-error/recipe.sh`. Its sandbox run used Python 3.12.3, the Python standard library only (`math.erf`, `math.expm1`), and implementation SHA-256 `f4f5209c7a3fadc8a7cbe9b48f8a19e5887347ca20726ffa0d6c95585b2fcf5b`. The original-attempt, environment pins, initial recipe run, and clean replay logs are in `evidence/`. The initial run and repeat produced the same value. The clean replay at `2026-12-14T13:09:31Z` also agrees; G1, G2, G3, and G5 pass, and G6 is not applicable. The complete result record is `result.json`.
