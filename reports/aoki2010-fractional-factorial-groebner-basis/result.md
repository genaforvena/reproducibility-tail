# Aoki and Takemura (2010): L8(2^7) lexicographic basis size

Claim (Example 2.1, equation (4)): the lexicographic reduced Gröbner basis of the design ideal has 7 polynomials. Paper value: 7. Computed value: 7. Verdict: reproduced. Basis: reimplemented.

The arXiv source archive is a single compressed TeX manuscript, with no executable or authors' software; the original attempt is recorded as `not-possible`. Example 2.1 prints the L8 design, its defining relations and its design ideal generators. The reimplementation transcribes the seven square relations and four defining-relation generators from that text and computes a reduced lexicographic basis using exact rational Buchberger operations. The output is the seven polynomials printed in equation (4).

An independent check evaluates the paper's seven displayed polynomials on all eight design rows generated from the printed relations and checks the quotient dimension: the leading monomials give 8 standard monomials, matching the eight distinct design points. Both the computation and cross-check run inside the sandbox.

Exact command: `bash reports/aoki2010-fractional-factorial-groebner-basis/recipe.sh`. Environment pins and source hash are in `evidence/environment-pins.txt`; original artifact evidence is in `evidence/original-attempt.log`; run output is in `evidence/recipe-run.log`. The clean replay is recorded in `result.json` when complete.

- G5 replay: the clean replay on 2026-12-14 returned 7 and agreed with the record. Its command output is preserved in `evidence/replay-2026-12-14T061819Z.log`.
