# Rerun result: sei2013-bingham-holonomic-p5-table1

## Verdict

**reproduced**, basis **reimplemented** (no authors' code exists).

- Claim: Table 1, row p=5, first component of G~(theta)/C(0) at theta = (0.4, 0.3, 0.2, 0.1, 0); paper value 1.224897; absolute tolerance 1e-5 (fixed in the queue before the run).
- Ours: 1.224896642578. Absolute difference 3.6e-7, inside tolerance.

## Method

The paper prints no code. I implemented its power series, eq. (21) with all multiplicities d_i = 1 (the theta entries are distinct), normalised by C(0) = 2 pi^{p/2}/Gamma(p/2):

C(theta)/C(0) = sum_k [prod_i theta_i^{k_i}/k_i!] [prod_i Gamma(k_i+1/2)/Gamma(1/2)] Gamma(p/2)/Gamma(|k|+p/2)

The first component of G~ is C itself (Corollary 2), so the claimed value is C(theta)/C(0). The sum runs over total degree until a whole degree adds less than 1e-15; it stops at degree 12.

I did not implement the holonomic gradient method; the claim's truncation target is epsilon = 1e-6, and the series at this small theta is exact to far better than that.

## Checks

1. Sandbox run: `reports/sei2013-bingham-holonomic-p5-table1/recipe.sh` through `tools/sandbox.sh`, log `evidence/run-sandbox-1.log`. Output: `VALUE p5_first_component 1.224896642578`.
2. Same code on the paper's p=2 row (theta = (1/4, 0)): 1.137579139 against printed 1.137579.
3. Closed form for p=2: C(theta)/C(0) = exp(1/8) I0(1/8) = 1.1375791387065, equal to the series value to 1e-15.

Before the sandbox run I also ran the script once locally (same output) to look at it; that local run is not the recorded evidence.

## Limits

- The value was not checked by a second method for p=5. Only the p=2 row has an independent closed form.
- Table 2 (an internal cross-check at a different parameter set) was not rerun.
- The paper text came from a PDF extraction (`evidence/paper-text-extracted.txt`); the equations and table rows were read from that text.
