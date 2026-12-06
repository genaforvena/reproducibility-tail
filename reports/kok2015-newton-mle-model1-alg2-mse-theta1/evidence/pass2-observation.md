# Kok ALG2 MSE pass 2 observation

The second clean numerical pass resumed from the preserved 79-row scratch file and ran the remaining datasets 80–100 in the sandbox. Exact invocation:

```sh
./tools/sandbox.sh kok2015-newton-mle-model1-alg2-mse-theta1 -- bash -c 'cd /work/source/linearizationApproximation; OCTAVE_HOME=/work/octave /work/octave/bin/octave-cli --no-gui --quiet --eval "addpath(\"/work\"); run_kok(80)" > /work/clean-pass2-continuation.log 2>&1; cat /work/clean-pass2-continuation.log'
```

The completed file `full-dataset-estimates-pass2.tsv` has exactly 100 ordered dataset rows and SHA-256 `551179dd52f11e0acfdedbb0d771cb5ef0dd86e0cd71bd20ac177a7bae97c606`, identical to pass one. A byte-for-byte comparison found all 100 rows identical. Octave printed `VALUE model1_alg2_mse_theta1 0.00010389758437492696`; the value is within the registered `0.0001 ± 0.00005` tolerance. The complete sandbox output is `pass2-complete.log`.

Environment pins are recorded in `environment-pins.txt` and `octave-explicit.txt`. The sandbox caps were 3 GiB memory, 200% CPU, and 900 seconds per command. Source commit was `2836e79757eb4ad85fef24a9851f3dddd3ec09d9`; the actual source archive digest was `e4ba6bc1a82ede51ff62b693c3527cf1f29eafa3949962892a56f015cbc89ece`, with the registered digest discrepancy documented in `archive-fetch.md`.
