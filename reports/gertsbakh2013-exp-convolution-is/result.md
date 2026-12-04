# Gertsbakh, Neuman & Vaisman (2013): exponential convolution IS estimate

## Claim and result

Section 3, Table 1, Model 1 reports `1.61e-22` for the mean of ten importance-sampling estimates. The registered absolute tolerance is `1.93e-23`. The reimplementation gives `1.5609510335639606e-22`, differing by `4.904896643604e-24`, within tolerance. The verdict is **reproduced**, basis **reimplemented**.

## Method and evidence

The published arXiv v2 archive (SHA-256 `f799f813af282f7539b0010ee0b02796fea91ab1845ae2100af09ff71a75564c`) contains the TeX manuscript and MATLAB exact-convolution code, but no executable implementation of the registered IS algorithm. The original-artifact assessment and sandbox inventory are in `evidence/original-attempt.log`.

The paper's Section 2, lines 390–415, specifies exponential proposals with rate `n`, the likelihood ratio, and the sum threshold. Section 3, lines 434 and 450, gives `N=100n`, `n=10`, and rate `0.03`; Table 1 lines 463–467 gives the ten-run mean `1.61e-22`. The recipe prints these excerpts on every run. The implementation is `impl/run.py` and uses the stated ratio in log space. The queue fixes seed 1; because the paper does not name a PRNG, the implementation uses Python's standard-library `random.Random` (MT19937). It does not search seeds or tune parameters.

## Rebuild and environment

Run `bash reports/gertsbakh2013-exp-convolution-is/recipe.sh`. It fetches and hashes the public source inside the fetch-enabled sandbox, then runs the reimplementation in a fetch-free sandbox. Python 3.12.3 and the standard library were used. The initial result and two additional clean runs are recorded in `evidence/initial-run.log`, `evidence/replay-run-1.log` and `evidence/replay-run-2.log`; all produced the same `VALUE` line. The precise sandbox pins are in `evidence/environment-pins.txt`.
