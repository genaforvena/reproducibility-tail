# yin2015-hpylori-logit-beta-table2: not-reproduced (cause: other)

**Claim (Table 2, model (1) on the Table 1 counts):** the ML estimate of beta, the treatment effect in the logit of model (1), is -0.87 (paper). Tolerance 0.01 absolute, fixed in the queue before the run. Deterministic.

**Our value:** beta_ML = -0.778862 (difference from the paper -0.091, outside tolerance 0.01). Basis `reimplemented`: the authors published no code (arXiv text only), so the fit was written from the paper's text.

## What was run

- Table 1 transcribed from the arXiv text and checked against a rendered image of the paper's table page (`evidence/table1-page23.png`). Two blank cells read as zero patients, as the queue entry says: (x1,x2,x3,x4)=(0,0,1,1) at z=0 and (0,1,1,1) at z=1. The image shows the blanks in those arms.
- Model (1): logit P(y=1) = a + b z + t1 x1 + t2 x2 + t3 x3 + t4 x4 + t5 z x2 + t6 z x3. Z = 1 is high dose. Binomial likelihood, 30 cells, 8 parameters.
- Pass 1 (`impl/fit.py`, stdlib Python Newton-Raphson from zero, 7 iterations): beta = -0.778862. All eight estimates: alpha 1.127, theta1 -0.625, theta2 -1.742, theta3 0.236, theta4 0.632, theta5 1.841, theta6 2.017. Paper Table 2: 1.19, -0.57, -1.82, 0.10, 0.55, 1.96, 2.18 for the same order. Log: `evidence/fit-run1.txt`.
- Pass 2 (`impl/second_pass.py`, different computation: score and profile likelihood, not the same iteration), log `evidence/second-pass-run2.txt`:
  - (a) At the paper's Table 2 vector the log-likelihood is -59.4395, and the score is not zero (largest component +0.42). So the paper's Table 2 vector is not the ML fit of these counts under model (1) as read.
  - (b) With beta fixed at -0.87, the best fit of the other seven parameters has log-likelihood -59.3889.
  - (c) The free ML vector has log-likelihood -59.3826. The likelihood is nearly flat in beta: beta = -0.87 costs only 0.006 log-likelihood units against the ML.

## Verdict and its limits

Not reproduced under these conditions: the ML estimate of beta from the printed Table 1 counts, under model (1), is -0.779, not -0.87. The paper's Table 2 vector is not a stationary point of the likelihood for these counts.

The cause is not diagnosed. The report records `other`. Candidate causes, none tested:

- The paper's fit used a different data reading or coding. The blank-cell reading is the most likely candidate, and the queue entry flags it. A different reading would be a different claim, so it was not tried to match the paper. The reading is recorded here for the next reader.
- The paper's optimiser or its convergence differs from a clean ML fit. The paper does not state the method.
- Table 2 is from another version of the text (the queue reads v1). Not checked; only v1 is in hand.

A later author's code, or the authors' data file, would settle it. Neither is published.

The tolerance and claim are unchanged. No value was tuned to match.
