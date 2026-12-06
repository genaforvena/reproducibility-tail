# Kok et al. (2015), Table 1 Model 1 ALG2 MSE

- **Claim:** `model1_alg2_mse_theta1` = 0.0001 ± 0.00005 (registered tolerance unchanged).
- **Our value:** 0.00010389758437492696.
- **Verdict:** reproduced in two numerical passes; both produced identical rows for all 100 datasets and an aggregate within tolerance.
- **Basis:** patched. The authors’ MATLAB entry point reaches the estimator but fails in its optional empty-trace plot under Octave. The kept driver skips only that plot and calls the authors’ unchanged estimator with the artifact’s model setup. Fidelity notes are in `evidence/implementation-debug.md`.
- **Original attempt:** failed; log at `evidence/original-attempt-octave.log`.
- **Commands and pins:** source commit `2836e79757eb4ad85fef24a9851f3dddd3ec09d9`; actual codeload archive SHA-256 `e4ba6bc1a82ede51ff62b693c3527cf1f29eafa3949962892a56f015cbc89ece`; micromamba 2.10.0; Octave 10.3.0; package URLs in `evidence/octave-explicit.txt`; sandbox limits in `evidence/environment-pins.txt`.
- **Clean recipe status:** after preserving earlier setup failures and timeouts, the official replay completed from scratch at 2026-12-06T15:59:20Z in 1067 seconds. It produced 100 ordered dataset rows and `VALUE model1_alg2_mse_theta1 0.00010389758437492696`, agreeing with the recorded value. The recipe runs two independent halves concurrently in isolated sandbox scopes, validates the combined table, then runs the aggregate in the sandbox. The clean replay log and produced TSV are `evidence/replay-2026-12-06T155920Z.log` and `evidence/recipe-dataset-estimates.tsv`.
- **Earlier numerical evidence:** complete pass 1 and pass 2 TSVs have identical SHA-256 `551179dd52f11e0acfdedbb0d771cb5ef0dd86e0cd71bd20ac177a7bae97c606`; both aggregate to 0.00010389758437492696.
- **Archive provenance:** the actual archive digest differs from the queue registration; alternate archive hashes and the unresolved discrepancy are recorded in `evidence/archive-fetch.md`.
