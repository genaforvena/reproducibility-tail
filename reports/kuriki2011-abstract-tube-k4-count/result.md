# Kuriki et al. (2011): abstract tube count for Tukey k=4

## Claim and result

Section 4, Table 4 reports 62 terms in the perturbed abstract tube for equal variances and k=4. The preregistered exact target is `abstract_tube_terms_k4=62` with absolute tolerance 0. The final exact feasibility implementation returned 62 in both runs. Verdict: **reproduced**, basis **reimplemented**.

## Method and evidence

The arXiv source archive (SHA-256 `80a68f3f166ee081fb45c4a980f72d059a6f57d6349bdcd028a2b9682b4e33ca`) contains the manuscript and figures, but no runnable R prototype. The result was reimplemented from Sections 2–4: each half-space uses the registered perturbation `b_i + epsilon^i`; exact rational Fourier–Motzkin elimination decides feasibility; candidate subsets are enumerated up to rank 3, with infeasible subsets pruning their supersets. The twelve inequalities use lexicographic pair order, positive difference then negative difference.

The first literal tableau transcription stalled on singleton `J=(0,)`; that failed development attempt is retained in `evidence/dev-attempt-01.log` and is not the basis for the result. The final implementation and two successful sandbox runs are in `impl/abstract_tube.py` and `evidence/pass1.log` / `evidence/pass2.log`. Source archive inspection and member listing are in `evidence/source-inspection.txt`; the unavailable original attempt is documented in `evidence/original-attempt.log`.

Exact rerun command: `bash reports/kuriki2011-abstract-tube-k4-count/recipe.sh`. It copies the implementation into `/mnt/mishe-scratch/reproducibility-tail/kuriki2011-abstract-tube-k4-count/impl/` and invokes `tools/sandbox.sh kuriki2011-abstract-tube-k4-count -- python3 /work/impl/abstract_tube.py` twice. Environment: Python 3.12.3; tools/sandbox.sh with CPU quota 200%, memory cap 3 GiB, wall cap 3600 seconds, and network disabled for both computation runs.
