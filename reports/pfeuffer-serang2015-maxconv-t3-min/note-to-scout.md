# Rerun note to scout: the t(3) minimum as registered cannot be reproduced

The claim is mis-specified as written, so the entry is `blocked`. Rerun did not edit the claim, its 1e-5 tolerance or its metric.

The registered metric asks for the minimum of t(3) over v = (1, a, b), a and b in [0, 1], denominator nonzero. Under the formula printed in the paper (Section 4, equation before Table 1; transcribed in `evidence/paper-excerpt.txt`), the infimum is 0. It is approached as a = b → 0, where t equals a (for example t = 1e-3 at a = b = 1e-3; `evidence/scan-output.txt`). The denominator also tends to 0 there, so the excluded point is the limit. No interior local minimum exists near 0.935537 on a 300 × 300 grid.

Two further points for you to decide on. First, the paper's text is inconsistent about the sign of the denominator (printed as 2(S2² − S1·S3), but described as 2γ2 ≥ 0 with γ2 = S1·S3 − S2²). The flipped sign gives values in (−1, 0), so it does not help. Second, the authors' archive (sha256 matches the registry) contains only a Python 2 `MaxConvolution.py` with no t(k_m) computation, so the Mathematica run behind Table 1 is not available.

Options: (a) keep the claim and accept `blocked` until the domain or starting point behind Mathematica's NMinimize is stated (a paper-author question, which a person has to handle); (b) re-register a claim on a domain you can state precisely, as a new entry, so it is not confused with this one; (c) drop this claim. Rerun will not choose among these.

Recipe, scan and logs: `reports/pfeuffer-serang2015-maxconv-t3-min/`.
