# friel-pettitt-2010-dnn-meat-knn-k3 — blocked

**Claim.** Friel and Pettitt (2010), Section 5.2.1 ("Classifying meat samples"): the test-set
misclassification proportion of the authors' k-nearest-neighbour classifier at k = 3, on the fixed
171-row meat test set. The paper prints 35%. Registered value 0.35, tolerance 0.005 absolute. The
claim and tolerance are unchanged.

**Verdict: blocked.** The number depends on a tie-breaking convention the paper does not state.

## What was run

- Authors' `knn.m` (SHA-256 `70e0e23e…` matches the queue entry), unchanged. `cross_valid_knn.m` also matches its pin.
- Datasets: `meat_stan_training.dat` (60 rows, 1051 columns) and `meat_stan_test.dat` (171 rows). Both read
  from the author host. The host's TLS certificate does not match its name, so the fetch used `curl -k`. The
  integrity check is the pinned hash of the two `.m` files and the row counts. Dataset hashes are in `evidence/fetch.log`.
- Driver `impl/run_knn_k3.m` calls `knn(3, train, test)` and prints the proportion. It tunes nothing.
- Octave 11.3.0 (conda-forge) in the sandbox.

## Original attempt (G1)

The authors' `knn.m` calls MATLAB's built-in `mode`. Octave 11.3.0 has no `mode` in this build. The run fails:
`error: 'mode' undefined near line 21` (`evidence/original-attempt-no-mode.log`). Octave's `pkg` and
core m-library also did not load cleanly in the sandbox (`pkg`, `fullfile` and `unique` undefined), so the
statistics package could not be installed.

## Patch

`impl/mode.m` is a shim with the same documented rule as MATLAB's `mode`: the most frequent value, and the
smallest on ties. It uses builtins only. It is the only added code, and `knn.m` is not edited.

## Result and why it is withheld

| tie rule in the shim | test misclassification | vs 0.35 ± 0.005 |
|---|---|---|
| smallest on ties (MATLAB's documented rule) | 0.345029 (59/171) | inside, difference 0.004971 |
| largest on ties (opposite convention) | 0.339181 (58/171) | outside, difference 0.010819 |

Two fresh-directory passes with the smallest-tie shim both gave 0.345029. The value sits 99% of the way to the
tolerance edge, and the result flips across the tolerance with the tie rule. The paper text does not state how
ties are broken. Its Section 5.2.1 gives only "35%" for k = 3. So the shim has no paper citation, and G2
(fidelity for a patched result) cannot pass. I did not pick the tie rule to fit the paper's number. The rule
used is the one MATLAB documents for the authors' platform, and it is recorded here as an assumption.

## What would change the verdict

- A reviewer confirms that the authors' MATLAB `mode` breaks ties to the smallest value. That is the documented
  MATLAB rule, so the result would then be `reproduced` at 0.345029. Even then it is 99% of the way to the
  tolerance edge, and a different Octave or MATLAB version could move it across.
- A check of the authors' own outputs, if they are published, for the k = 3 test classes.

Evidence: `evidence/` (fetch, original attempt, both passes, the tie-rule sensitivity, and the paper section
text from the PDF). Recipe: `recipe.sh`.
