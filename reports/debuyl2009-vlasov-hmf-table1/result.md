# debuyl2009-vlasov-hmf-table1: reproduced (reimplemented)

**Paper:** P. de Buyl, "Numerical resolution of the Vlasov equation for the Hamiltonian Mean-Field model", arXiv:0905.3647 (v1).

**Claim (registered, not edited):** Section 4.1 and Table 1, G512 row, U column: max over t of |U(t)-U(0)|/U(0) = 2.0e-4 (N_theta = N_p = 512, dt = 0.1, p in [-4.5, 4.5], Gaussian initial condition Eq. (7) at U = 0.51, eps = 1e-4). Tolerance 5e-6 absolute.

**Paper value:** 2.0e-4. **Our value:** 2.022e-4 (difference 2.2e-6, inside tolerance).

**Verdict:** reproduced. **Basis:** reimplemented. The paper releases no code and its Fortran 90 source is not available, so the rerun reimplements the Section 3 scheme in C (`impl/hmf_vlasov.c`). Original attempt: not possible (no artifact).

## Choices not fixed by the text

- The Table 1 text does not state the run length T. The rerun uses T = 400, the time axis of Figures 2-3. The maximum occurs at t = 17.9, so the same value results for max over t <= 100.
- p grid: inclusive on [-4.5, 4.5], dp = 9/(N-1). Spline end conditions: periodic in theta, natural at the p ends, f = 0 outside the box.
- Normalisation: the text's Eq. (7) integrates to 2*pi over [0, 2*pi); the rerun divides by 2*pi so that the mass is 1, as the paper states (L1 normalised to 1). With this the initial energy is U(0) = 0.51, as the paper states.
- beta = 1/(2(U - 1/2)) = 50 at U = 0.51, read from the paper's formula; this is consistent with the homogeneous-state energy.

## Context (not the claim)

| run | max drift | paper (Table 1) |
|---|---|---|
| G64 | 5.22e-4 | 3.2e-4 (not matched) |
| G128 | 2.017e-4 | 2.0e-4 |
| G256 | 2.022e-4 | 2.0e-4 |
| G512 | 2.022e-4 | 2.0e-4 (claim) |

G64 does not match the paper's lowest-resolution entry. The rerun's G64 differs in the choices above, and the claim is G512 only; it is recorded, not explained.

## Command and pins

- `reports/debuyl2009-vlasov-hmf-table1/recipe.sh` (copies the source, builds with gcc 13.3.0 `-O2 -std=gnu11 -lm`, and runs G64/G128/G256/G512 in `tools/sandbox.sh`).
- Source sha256: see `evidence/source-sha256.txt`.
- Cost: G512 at T = 400 is about 1 minute on one CPU core.

## Evidence

- `evidence/recipe-run.txt` (full log), `evidence/build.txt`, `evidence/run-G*.txt`, `evidence/run-G512.csv` (U, M, L1, L2 per step).
- Replay: not yet (G5 pending; first replay is due after the result is ledgered).
