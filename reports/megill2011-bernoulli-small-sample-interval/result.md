# Megill & Pavicic (2011): Bernoulli interval endpoints

## Claim and result

Section 2, Example 1 reports the central 80% interval endpoints 0.017 and 0.319 for five trials with zero successes under a uniform prior. The registered absolute tolerance is 0.0005 for each endpoint.

The reimplementation gives lower endpoint 0.0174068061473101 and upper endpoint 0.318707930942039. Their absolute differences from the printed values are 0.0004068061473101 and 0.000292069057961. Both are within tolerance, so the verdict is **reproduced**, basis **reimplemented**.

## Method and evidence

The official arXiv v1 source is a single TeX manuscript (SHA-256 `c69916c417c118ef3409638914b1841049cbfa2ebb6268635fa5d8d79b59c549`), not a runnable author program. The original-artifact check and the initial mistaken tar inspection are preserved in `evidence/original-attempt.log`; no paper code was run.

The paper's Section 2, Eqs. (conf1) and (conf2), specifies the quantiles of the regularized incomplete beta distribution. For `m=0`, `n=5`, the beta shapes are `(1,6)`, and `c=0.8` gives quantile probabilities 0.1 and 0.9. The implementation uses the integer-shape binomial-tail identity and bisection. Its independent algebraic cross-check uses `I_x(1,6)=1-(1-x)^6`; both pairs agree within 1e-14. The paper source lines used are 100, 246–264, and 273–277 of the decompressed source, as recorded by the recipe log.

## Rebuild and environment

Exact command: `bash reports/megill2011-bernoulli-small-sample-interval/recipe.sh`.

The recipe fetches and hash-checks the public paper source in the fetch-enabled sandbox, then runs the reimplementation in the fetch-free sandbox. The computation environment is Python 3.12.3 with the standard library only; the full environment pins and sandbox command are in `evidence/environment-pins.txt`. Two runs from a removed scratch directory produced the same `VALUE` lines; logs are `evidence/replay-run-1.log` and `evidence/replay-run-2.log`.
