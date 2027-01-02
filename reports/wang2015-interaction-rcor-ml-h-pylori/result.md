# wang2015-interaction-rcor-ml-h-pylori: reproduced

**Claim (Section 4.2 text and Table 3, model (25), ML on the Table 1 counts):** RCOR = exp(beta3) = 8.85. Tolerance 0.005 absolute, fixed in the queue before the run. Deterministic.

**Our value:** RCOR = 8.8510886 (difference +0.0010886, margin 22% of the tolerance). Basis `reimplemented`: arXiv:1501.05119v1 gives no code or software link, so there was no authors' artifact to run; the fit was written from the paper's text.

## What was run

- Table 1 (page 14 of the arXiv v1 PDF) transcribed from the pdftotext extract (`evidence/arxiv1501.05119v1-pdftotext.txt`). Columns: x1 age, x2 gender, x3 resistance; treatment (z1 therapy, z2 environment). Blank printed cells have no patients and contribute nothing to the likelihood, so they are omitted. **The queue entry says "24 binomial cells"; the printed table has 30 non-blank cells.** It has 8 covariate strata (x1, x2, x3 combinations) by 4 treatment cells = 32 slots; 6 strata print all four cells and 2 strata ((0,0,1) and (0,1,1)) leave the (z1,z2)=(0,1) cell blank, so 30 non-blank. Fitted on 30 cells.
- Model (25): logit P(y=1) = a + b1 z1 + b2 z2 + b3 z1 z2 + t1 x1 + t2 x2 + t3 x3 + t4 z1 x2. Binomial log-likelihood, 8 parameters. `impl/fit.py`, stdlib Python, Newton-Raphson.
- Pass 1 (`evidence/fit-run1.txt`), Newton from zero, 7 iterations, final score max |g| = 2.4e-15, log-likelihood -58.7921657613:
  - alpha 1.19104, beta1 -0.87246, beta2 0.09760, beta3 2.18054, theta1 -0.57335, theta2 -1.82678, theta3 0.55207, theta4 1.95681.
  - Paper Table 2 (same order): 1.19, -0.87, 0.10, 2.18, -0.57, -1.82, 0.55, 1.96. All agree to the printed precision.
  - RCOR = exp(2.18054) = 8.85109. Paper: 8.85.
- Pass 2 (same script, second start from the paper's Table 2 vector), 4 iterations, final score max |g| = 3.1e-15, log-likelihood identical to pass 1 to 1e-11. Max |beta pass1 - beta pass2| = 4.4e-16. RCOR = 8.85109 again.

## Cross-checks and limits

- The Table 1 transcription is from a text extract, not from a rendered image of the page. The agreement of all eight fitted parameters with the paper's Table 2 (to two decimals) is evidence the transcription is right, and a wrong cell would usually move them. The scout's pre-registration refit (queue entry) gives the same beta3 = 2.1805 and RCOR = 8.8511; that is the scout's own fit, not independent of the paper's data, so it is not a separate confirmation.
- Table 2's covariance matrix is not reproduced here (the paper's covariance adjusts for over-dispersion, which the claim does not depend on).
- The claim is the point estimate only. Table 3's confidence intervals are not in the claim and were not checked.

## Verdict

reproduced, basis `reimplemented`: the paper's RCOR = 8.85 is matched within the registered tolerance 0.005 by a refit of model (25) to the printed Table 1 counts, by two different starts.

## Command and pins

- `reports/wang2015-interaction-rcor-ml-h-pylori/recipe.sh` (runs `impl/fit.py` through `tools/sandbox.sh`, sandbox Python 3, stdlib only, no network).
- Environment: the sandbox's python3 (stdlib only; no packages pinned). Sandbox caps as set by `tools/sandbox.sh`.

## Evidence

- `evidence/fit-run1.txt`: both passes, parameters and VALUE lines.
- `evidence/arxiv1501.05119v1-pdftotext.txt`: the paper text the Table 1 transcription came from.
- `impl/fit.py`: the fit and the transcription.
