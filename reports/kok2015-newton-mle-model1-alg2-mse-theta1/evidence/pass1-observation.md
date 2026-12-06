# Kok ALG2 MSE pass 1 observation

The continuation completed datasets 47–100 in the sandbox using the pinned source tree and Octave environment. The exact invocation was:

```sh
./tools/sandbox.sh kok2015-newton-mle-model1-alg2-mse-theta1 -- bash -c 'cd /work/source/linearizationApproximation; OCTAVE_HOME=/work/octave /work/octave/bin/octave-cli --no-gui --quiet --eval "addpath(\"/work\"); run_kok(47)"'
```

The authors' documented wrapper attempt is preserved at `original-attempt-octave.log`; it reached ALG2 and then failed in the optional plot because the NUM trace is empty. The workaround driver is `../impl/run_kok.m`, which skips only that plot and invokes the authors' unchanged estimator for each fixed model-1 dataset.

The combined per-dataset estimates are in `full-dataset-estimates-pass1.tsv` (SHA-256 `551179dd52f11e0acfdedbb0d771cb5ef0dd86e0cd71bd20ac177a7bae97c606`). Independent row validation found 100 rows, IDs exactly 1 through 100. Octave printed `VALUE model1_alg2_mse_theta1 0.00010389758437492696`; recomputing the mean of the stored squared errors gives `0.00010389758437492699` (roundoff difference 3e-20). Both are within the registered `0.0001 ± 0.00005` interval.

Environment pins: sandbox limits are in `../evidence/environment-pins.txt`; micromamba 2.10.0 SHA-256 and Octave 10.3.0 exact package URLs are in `../evidence/environment-pins.txt` and `octave-explicit.txt`. The fetched source is commit `2836e79757eb4ad85fef24a9851f3dddd3ec09d9`; actual codeload archive SHA-256 was `e4ba6bc1a82ede51ff62b693c3527cf1f29eafa3949962892a56f015cbc89ece`, differing from the registered digest. Alternate GitHub archive hash checks are documented in `archive-fetch.md`; provenance remains unresolved.

This is one completed pass, not yet a final verdict: a clean repeat and the report gates remain owed. The aggregate estimate and tolerance comparison would change if a clean pass produces a different value or any dataset row differs.
