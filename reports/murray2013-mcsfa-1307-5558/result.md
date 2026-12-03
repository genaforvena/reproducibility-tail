# Murray et al. (2013): result

**Verdict: blocked** (no estimate produced; basis `-`).

## Registered claim

Section 4.3 reports a BIC of −35930.61 for the q=3, G=2 MCStFA fit to the 104-sample, 182-gene Chowdary breast and colon matrix. The registered absolute tolerance is 0.005. The claim and tolerance are unchanged from `queue/murray2013-mcsfa-1307-5558.json`.

## What was established

- The authors’ arXiv v3 source archive was fetched in the sandbox. Its complete contents are the paper TeX and figures; there is no runnable program. The queue entry also states no author software is supplied. The original attempt is therefore `not-possible` (not a failed execution).
- The public Chowdary matrix is available from the current Schliep Lab supplement page. It has 104 samples and 182 probe rows; its hash and source are recorded in `evidence/original-attempt.txt`. The older Rutgers URL recorded by the scout is no longer available.
- The paper gives the AECM equations and some initialization values, but directs all remaining initial parameter values to be “analogous” to Baek et al. (2010), without selecting a construction for the remaining starting parameters. It also names Aitken acceleration for convergence without giving a numeric stopping threshold. These choices affect a local maximum-likelihood fit and the resulting BIC. The paper’s hclust labels alone do not determine the omitted starting values or stopping rule.

## Why blocked

This is not blocked because author code is missing: the charter requires reimplementation when code is absent. It is blocked because the paper does not specify the remaining initial parameter construction or the numeric convergence threshold needed to determine the fit. Choosing either by guesswork and then comparing BIC would introduce an unregistered fit specification. No value was tuned or produced. Cause: `unstated-parameter`.

## Reproduction command

`reports/murray2013-mcsfa-1307-5558/recipe.sh` fetches the published source bundle and public matrix through the sandbox and verifies their observed hashes, then prints the blocked disposition. It does not claim to have rerun the model.

## Evidence

The original-artifact source list, hashes, data availability, and exact paper passages are recorded in `evidence/original-attempt.txt`. The exact queue commit used is recorded in `result.json`. No scratch output is retained as a result.
