# barabesi-pratelli-2012-universal-generator-poisson-lambda100

**Paper:** Barabesi & Pratelli (2012), "A note on a universal random variate generator for integer-valued random
variables", arXiv:1211.0815v1. **Field:** statistics (random variate generation).

**Claim (registered, paper text):** Section 3, Table I, row A_m* (proposed generator), column lambda=100: the expected
number of proposal iterations per accepted Poisson(100) variate, with m = round(lambda) = 100, from the
expected-complexity formula of Section 2. Paper value **1.58**, absolute tolerance **0.005**.

**Our value:** **1.5764023381** (pass 1, 200000 Simpson panels) and **1.5764023415** (pass 2, 400000 panels).
Difference from the paper: 0.0036 (inside the 0.005 tolerance). **Verdict: reproduced.**

**Basis: reimplemented.** The arXiv PDF holds paper text only; no executable author code exists
(original attempt: `not-possible`, logged in `evidence/fetch.log`). The SHA-256 of the fetched PDF equals the
registered value (463b46d7...2214f).

## What was implemented (impl/barabesi_eci.py)

- rho = (1/pi) * integral over [0, pi] of |psi_X(t)| dt, with psi_X(t) = exp(lambda (e^{it} - 1)) (Section 3).
- sigma = (1/pi) * integral over [0, pi] of |E[(X - tau)^2 e^{itX}]| dt, with the closed form
  |G| * |lambda^2 s^2 + lambda s (1 - 2 tau) + tau^2|, s = e^{it}, |G| = exp(lambda (cos t - 1)).
- sigma-tilde = Round(sqrt(sigma / rho)) + 1/2.
- E_tau = 2 (sigma-tilde * rho + sigma / sigma-tilde) (Section 2, Result 2).
- The integration range is [0, pi], not [0, infinity): X is integer-valued, so psi_X is 2 pi-periodic and the
  inversion integrates over one period (Section 2 remark on the finite range). An integral over [0, infinity)
  diverges for the Poisson, because |psi_X| does not decay.

## G2 (parameter check against the paper)

The formulas were read from the paper's text extraction, and parts of that extraction are garbled (the symbols
for sigma-tilde and the square root were lost). Two checks support the reading:

1. Dimensional: sigma-tilde is a width in x-units, and sigma/rho has units of x^2, so sigma-tilde is the square root.
2. The paper says the complexity is "nearly equivalent to 4 sqrt(rho sigma)" for large lambda. With the square root,
   E -> 4 sqrt(rho sigma) = 4/sqrt(2 pi) = 1.596 as lambda grows, which is the paper's asymptote.

The decisive check is Table I itself. Our E_tau at tau = round(lambda) for every printed column matches the paper to
two decimals:

| lambda | paper | ours (pass 1) | sigma-tilde |
|---|---|---|---|
| 1 | 1.99 | 1.991176 | 1.5 |
| 2 | 1.83 | 1.833931 | 1.5 |
| 5 | 1.66 | 1.660144 | 2.5 |
| 10 | 1.61 | 1.614601 | 3.5 |
| 20 | 1.59 | 1.586878 | 4.5 |
| 50 | 1.58 | 1.580691 | 7.5 |
| 100 | 1.58 | 1.576402 | 10.5 |

(from `evidence/run-pass1.log`). Before the square-root correction the same code gave 7.87 at lambda=100 and grew with
lambda, so the table was the check that selected the correct formula.

## Evidence

- `evidence/fetch.log`: PDF SHA-256, registered-value comparison, G1 original attempt.
- `evidence/run-pass1.log`, `evidence/run-pass2.log`: per-column CHECK lines and RESULT/VALUE lines.
- `evidence/recipe-run.log`: the full recipe run from the committed recipe (fetch, pass 1, pass 2).
- `impl/barabesi_eci.py`: the reimplementation.

## Exact command and pins

`bash reports/barabesi-pratelli-2012-universal-generator-poisson-lambda100/recipe.sh`. Every run goes through
`tools/sandbox.sh`. Python 3 (interpreter in the sandbox's /usr), `-I` isolated mode, standard library only. Composite
Simpson quadrature on [0, pi]; no external numerical packages.

## Caveats

- Tolerance margin: 0.0036 against 0.005. The paper prints two decimals, so the paper's own rounding allows
  1.575 to 1.585. The value 1.5764 sits inside that band, near its lower end.
- The PDF was fetched on the host with curl (a download only, no code run) for the first look at the paper. The
  recipe refetches it inside the sandbox; both gave the same SHA-256.
- The sigma-tilde rounding (Round of the square root, plus 1/2) is the paper's; its sensitivity was not explored.
  The Table I check covers seven columns, all consistent.
