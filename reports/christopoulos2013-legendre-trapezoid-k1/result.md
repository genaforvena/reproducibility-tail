# christopoulos2013-legendre-trapezoid-k1: blocked (claim mis-specified)

**Claim (registered, unchanged):** Table 1, column P_k(x), k=1: β_1 = 12.33649, tolerance 1e-4 absolute.
The registered method is "formula (22)".

**Verdict: blocked.** Basis: `reimplemented` (no code published; arXiv v1 names only a third-party
Fortran routine for comparison). The claim cites the wrong estimator for the column it names, so it
cannot be tested as written. Details and the request to the scout are in `note-to-scout.md`.

## What was checked

- Paper (arXiv:1311.7525v1), read from the PDF pages 4, 5 and 10 (rendered images, via the Read tool):
  - eq. (22) = trapezoid estimate with orthonormal 𝒫_k; its output is the column 𝒫_k, k=1: 12.44636.
  - eq. (21) = the simple-polynomial trapezoid ratio; the column P_k is its output (k=1: 12.33649).
  - eq. (23): f(x) = sin(3x)cos(5x)e^{-x} + 3 sin(πx)e^{x/2} on a grid of 629 equispaced points on [-π,π].
  - eq. (16): t = x/π maps [-π,π] to [-1,1].
- Estimator check: eq. (22) on the as-printed f gives β_1 = 2.4349902 (orthonormal, trapezoid on t, h = 2/628).
  Analytic self-check (f=t, f=1, f=t²) reproduces the exact normalised coefficients to ≈1e-5
  (`evidence/selfcheck-sandbox.txt`), so the estimator is right.
- Reading sensitivity for eq. (23) (`evidence/readings-sandbox.txt`): swapped exponents and a
  no-exponential variant give other values; none matches any Table 1 column.
- Discrete least squares (eq. 20 style) on the as-printed f gives β_1 = 2.95265 (`evidence/trapezoid-run1.txt`).
- Cross-check of the data reading (`evidence/sumsq-reading.txt`): Σ(y−ȳ)² = 14994.5 on the as-printed
  reading, against the paper's Table 2 "[−π,π]×[y_min,y_max]" entry 13132.6. This is not a clean match,
  and the Table 2 definition is not stated, so it is recorded but not used.

## Values

| Quantity | Paper | Ours (as printed eq. 23) | Note |
|---|---|---|---|
| 𝒫_k column, k=1 (eq. 22) | 12.44636 | 2.43499 | the cited method |
| P_k column, k=1 (claim) | 12.33649 | 1.98816 (unnormalised trapezoid), 2.95265 (discrete LS) | registered value; the P_k method is eq. (21), not (22) |

Across k=0..3 the ratio paper/ours is not constant (k=0: 0.023; k=1: 5.1; k=2: 2.9), so no single
normalisation explains the table.

## Why not "not-reproduced"

The method's rule is that a `reimplemented` mismatch is not published as not reproduced until it has an
independent cross-check. The estimator passed an analytic check, but the claim itself names an estimator
that does not produce the named column. Until the scout re-specifies the claim, no verdict about the
printed value is fair.

## Reproduce

`reports/christopoulos2013-legendre-trapezoid-k1/recipe.sh` (all runs in the sandbox; the impl is under `impl/`).
Environment: system python3, stdlib only, in the sandbox (bwrap, no network).
