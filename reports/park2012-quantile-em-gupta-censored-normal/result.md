# park2012-quantile-em-gupta-censored-normal: reproduced (basis: reimplemented)

**Claim (registered 2027-01-01, queue commit 0504b16).** Park (2012), arXiv:1203.4468v2, Section 7.1,
Table 5, QEM column, s = 10: mu(10) = 1.7424 and sigma(10) = 0.0793, for Gupta's censored normal data
with K = 1000 quantile points, start mu(0) = 0, sigma(0) = 1. Tolerance 0.0005 (absolute), fixed at registration.

**Verdict: reproduced. Basis: reimplemented.** The paper publishes no code, so the QEM iteration was
written from the paper's equations (23)-(26) with QEM quantiles, and the truncated-normal quantiles
for the right-censored observations take the limit Phi(+inf) = 1.

| value | paper | ours | difference | tolerance |
|---|---|---|---|---|
| mu(10) | 1.7424 | 1.7423597662 | 4e-5 | 0.0005 |
| sigma(10) | 0.0793 | 0.0793267102 | 3e-5 | 0.0005 |

**Command.** `bash reports/park2012-quantile-em-gupta-censored-normal/recipe.sh`, which runs
`impl/qem.py` through `tools/sandbox.sh` (no network, read-only root).

**Environment.** Python 3 from the sandbox `/usr` (stdlib only: `math`, `statistics.NormalDist`).

**Evidence.** `evidence/pass1-recipe.log` (sandbox output), `evidence/original-attempt.log` (no code
published), `evidence/source-equations.md` (which parts of the paper text were read verbatim).

**Source check.** The paper's pages were read as images from the PDF copy kept at
`evidence/paper-1203.4468v2.pdf`: eqs. (23)-(26) and the A_i/B_i formulas on pp. 13-14, and Table 5 and the
Section 7.1 parameters (start mu(0)=0, sigma(0)=1, K=1000, ten iterations, the censored data) on p. 21.
The registered values (1.7424, 0.0793) match the printed Table 5 QEM column.

**Cross-check.** The reimplementation's iterates match the Table 5 QEM column at every step s = 1..10 to
four decimals (scratch run, not part of the recipe; the recipe prints only s = 10).

**Limits.** One implementation, no second pass, no sensitivity study. The right-censored case (b = +inf) is
taken as the limit Phi(+inf) = 1; the paper does not write this out, but the printed iterates agree with it.
