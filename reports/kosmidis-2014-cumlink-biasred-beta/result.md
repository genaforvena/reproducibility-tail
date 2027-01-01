# kosmidis-2014-cumlink-biasred-beta — reproduced (basis: reimplemented)

**Claim.** Kosmidis (2014), Section 4, Example 4.1 (lines 825–829): the bias-reduced estimate of the common
slope beta in the proportional-odds cumulative link model, on the two representations of the Table 4.1 counts,
is printed as -1.761. Registered value -1.761, tol_abs 0.0005 (half a unit in the third decimal). Claim and
tolerance are unchanged from queue commit `1747efeb`.

**Verdict: reproduced, basis reimplemented.** Our value is **-1.76089377** (difference 0.00010623, 21% of the tolerance).

## Original attempt (G1)

The arXiv v3 source (SHA-256 `1b03b855…` matches the queue entry) contains paper text only, no code. The
authors' supplementary R code is linked from the UCL software page, which returns an HTTP 403 Cloudflare
challenge to the sandbox fetch (`evidence/fetch.log`, `evidence/fetch-probe.log`). So the original attempt
`failed` (the code could not be fetched), and the basis is `reimplemented`.

## What was reimplemented (impl/)

- `impl/rbcumlink.R`: cumulative logit with one slope, eta_s = alpha_s - beta x_r, logistic G, k = 4 categories.
  Score and Fisher information; bias-reducing adjusted score eq. (adjustedScore2) with c_rs = ½ m_r g'_rs v_rss
  (eq. add.adj), v_rss from V_r = Z_r F^-1 Z_r' (eqs. adjustment, adjustment2). The reduced-bias estimate solves
  U*(delta) = 0 by Newton iteration.
- `impl/run_example41.R`: the two representations of the counts (three rows and two rows, as printed in Table 4.1).

## Checks (G2, all from the paper's own text)

- Counts: the sandbox greps `brclm.tex` for both count rows (1 and 2 matches), so the inputs are the paper's.
- Sanity check against the paper: ML slope -1.944498 (paper -1.944), SE of the reduced-bias slope 0.850349
  (paper 0.850).
- Invariance, which the paper claims: both representations give the same reduced-bias slope, -1.76089377.
- Three starting points converge to the same root (residual below 3e-14).

## Reproduction (G3)

`recipe.sh` ran twice in fresh run directories with the same output: `VALUE bias_reduced_po_beta -1.76089377`
(`evidence/run-pass1.log`, `evidence/run-pass2.log`). All code ran inside `tools/sandbox.sh`.

## Notes and limits

- The ML sanity check prints R warnings ("NaNs produced" in `log(pi)`), from BFGS trial points where alpha_3
  runs to very large values and a category probability underflows. The reduced-bias fit does not use that path and
  is clean. The warnings are kept in `evidence/run-pass1.log`.
- The authors' own code was not available, so this is a reimplementation from the paper's equations. The match
  shows that the paper's description is enough to reproduce the printed value; it does not show that the shipped
  code gives it.
- No cross-check route beyond the internal checks above is recorded, so `cross_check` is `na`.
- G5 replay is not yet done; this result enters the replay-due schedule.

## Reproduce

`reports/kosmidis-2014-cumlink-biasred-beta/recipe.sh` (fetch → sandboxed Rscript, two passes).
Toolchain: R 4.6.2 from conda-forge, micromamba inside the sandbox; no network after the fetch step.
