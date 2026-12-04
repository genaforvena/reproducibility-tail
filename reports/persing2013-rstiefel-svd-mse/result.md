# Persing et al. 2013 rstiefel posterior MSE

## Claim and result

Section 2.2 reports a seeded posterior mean matrix MSE of `0.1315899` after 2,500 Gibbs iterations (seed 1). The registered absolute tolerance is `0.001`. The published R example produced `0.13105291378470998` in both runs, an absolute difference of `0.00053698621529002`; verdict: **reproduced**, basis **original**.

## Method and evidence

The official arXiv 1304.3673v1 source archive matched its registered SHA-256 and contains the Section 2.2 code blocks. Those statements were transcribed into `impl/published_example.R` without changing the data generation, sampler, seed or MSE expression; the final `VALUE` output is report instrumentation. The authors' `rstiefel` 1.0.1 package built and loaded from the CRAN source archive, SHA-256 `ef3981285254e389097b06b18894a35b4c6d42a3a69ad942e3857d2ca6917618`. The two attempt logs and exact environment pin are under `evidence/`.

The queue's Archive URL for 1.0.1 returned HTTP 404; the registered version was available at CRAN's current source URL and was hash-checked. This did not prevent the original example from running. The setup note records a recovered metadata-capture error (missing `R_LIBS`); it did not affect the paper run.

## Rebuild

Exact command: `bash reports/persing2013-rstiefel-svd-mse/recipe.sh`. It fetches and verifies the manuscript, package and micromamba archive, installs the explicit conda-forge environment, builds the authors' package, and runs the published example twice, all through `tools/sandbox.sh`. The recipe emits one `VALUE posterior_mean_matrix_mse` line from the second run. G5 remains scheduled for a separate clean replay.
