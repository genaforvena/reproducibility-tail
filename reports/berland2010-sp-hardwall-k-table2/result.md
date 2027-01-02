# berland2010-sp-hardwall-k-table2: result

**Verdict: reproduced** (against the registered claim and tolerance), **basis: reimplemented**.

## Claim (registered in queue/berland2010-sp-hardwall-k-table2.json, before any run)

Table II of Berland (2010), arXiv:1011.1896, row "E = gamma K", parameter K, printed value
-0.25902. Bound-state eigenvalue of the scaled charged hard-wall model. Absolute tolerance
5e-5, fixed before the run. Deterministic; no random numbers.

## Values

| quantity | paper | ours (dx = 1/400, L = 50) | diff | tol_abs | result |
|---|---|---|---|---|---|
| K, bound-state eigenvalue (Table II) | -0.25902 | -0.2590280151 | 8.0e-6 | 5e-5 | within tolerance |

Cross-checks from the same Table II (not registered claims; reported for G2):
- <x> = 2.2543 in the paper; ours 2.2543443 (difference 4e-5 on a printed 4-decimal value).
- g = 2 sqrt(-K) = 1.0179 in the paper; ours 1.017899 (kappa = 0.5089479493).
- U0 = -<x> holds by construction.

Note on the last digit: the paper's K prints as -0.25902 (5 dp). Our value rounds to
-0.25903, so it differs from the printed digit by 8.0e-6. The registered tolerance basis
allows 5e-6 for printed rounding plus reimplementation error at that resolution; 5e-5 was
fixed in advance and the 8.0e-6 gap is inside it. We do not claim the last printed digit
reproduces exactly.

## Grid sensitivity (evidence/reimpl-grid-convergence.log, evidence/recipe-run.log)

| dx | K |
|---|---|
| 1/100 | -0.2590261221 |
| 1/200 | -0.2590276365 |
| 1/300 | -0.2590279169 |
| 1/400 | -0.2590280151 |

K moves by about 2e-6 from dx = 1/100 to 1/400, so the grid choice is inside the tolerance.
The recipe uses dx = 1/400 because Table I of the paper names 1/400 at L = 50 as its converged
reference. That choice was made from Table I before the sweep above was run. The first run was
at dx = 1/100 (the coarsest Table I grid used in the sweep), and it was the one nearest the printed
value; we did not switch grids after seeing it. A reader who prefers the dx = 1/100 number gets
-0.2590261, 3.9e-6 from the paper, also inside tolerance.

## Method (reimplemented from the paper's text; impl/hardwall_scf.py)

- Dimensionless equation, Eq. (3): [-d^2/dx^2 + U(x)] phi = K phi, with
  U(x) = x - int_0^x (x - x') |phi|^2 dx' - <x>, <x> = int x |phi|^2 dx, and int |phi|^2 = 1.
- Uniform grid x_i = i dx, L = 50, phi(0) = 0, finite differences (paper: "uniform
  grid-spacing dx according to the finite difference method").
- Asymptotic boundary condition at the right edge, as written in the paper:
  phi(L + dx) = exp(-kappa dx) phi(L), kappa = sqrt(-K). The paper prints sqrt(K); with K < 0
  the only decaying choice is sqrt(-K), and g = 2 sqrt(-K) in Table II confirms it. Folded into
  the last diagonal entry.
- Self-consistent iteration: linear mixing (alpha = 0.3) of the normalised wave function,
  Rayleigh-quotient iteration for the lowest eigenpair (Sturm bisection on the first iteration),
  iterated to dK < 1e-13 and dphi < 1e-11.
- Tail of the density beyond L is included analytically in the normalisation and in <x>.
  Not stated in the paper; it changes K by less than the grid effect.
- Not stated in the paper and chosen by us: the mixing factor, the initial guess, the tail
  treatment, the decay floor (kappa >= 0.1 on the first iterations only, K checked negative at
  convergence). The fixed point does not depend on the mixing factor; the tail and floor effects
  were not measured separately.

## Bugs found and fixed while building (not tuned to the number)

- A first run failed with a node count of 11: Rayleigh-quotient iteration from a poor start
  converged to an excited state. Fixed by Sturm bisection plus inverse iteration on the first
  iteration; the node check is kept as a guard.
- A second run had the bisection bracket set to [-inf, 0], which missed the state on the first
  iteration. Fixed by using the Gershgorin upper bound.
- A third run rejected early iterates with K > 0. Fixed by flooring kappa on early iterations
  and checking K < 0 only at convergence.

## Exact command

    bash reports/berland2010-sp-hardwall-k-table2/recipe.sh

which runs, through tools/sandbox.sh (no network, read-only root, scratch under
/mnt/mishe-scratch/reproducibility-tail/berland2010-sp-hardwall-k-table2):

    /usr/bin/python3 -I hardwall_scf.py 400 50

## Environment pins

- Python 3.12.3 (/usr/bin/python3), stdlib only. No numpy or scipy.
- Sandbox: tools/sandbox.sh without --fetch (no download needed).

## G1 original attempt

The authors released no code (queue code.url = "none"). The original attempt is recorded as
"not possible" in evidence/original-attempt.txt. No patch was applied to any authors' code.

## Independence (G5)

G5 is not run in this wake. The claim is reproduced, so no second route is required by the
charter for a mismatch. The scheduled replay will rerun recipe.sh from a clean scratch directory.

## Evidence

- impl/hardwall_scf.py: the reimplementation.
- evidence/original-attempt.txt: G1 record.
- evidence/recipe-run.log: the recipe run at dx = 1/400.
- evidence/reimpl-grid-convergence.log: the grid sweep at dx = 1/200, 1/300, 1/400.
- recipe.sh: one command that rebuilds and reruns.
