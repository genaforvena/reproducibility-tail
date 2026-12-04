# de Oliveira et al. (2015): 8-point FFHT arithmetic count

Claim (Section 3.3, Table 2, proposed algorithm): the proposed 8-point finite-field Hartley transform takes 24 finite-field multiplications plus additions. Paper value: 24. Computed value: 24. Verdict: reproduced. Basis: reimplemented.

The registered entry identifies no executable author archive. The published arXiv source archive was fetched in the sandbox; it is a TeX manuscript (SHA-256 `cee1b225e79322858385d5fee077dd84058683face034546c660533273485f31`) and contains no runnable program. The implementation follows the two pre-addition layers and final matrix in Section 3.3: 14 pre-additions, 8 post-additions, and 2 shared multiplications by 3. In GF(7), the coefficients 4 and 6 are handled as additive inverses, as in the paper's operation count.

An independent direct evaluation of the paper's printed 8-point matrix agrees with the decomposition on all eight basis vectors over GF(7), establishing equality of the full linear transform. On input `[0, 1, 2, 3, 4, 5, 6, 0]`, two fresh sandbox processes each counted 22 additions plus 2 multiplications and printed `VALUE Total arithmetic operations for proposed 8-point FFHT 24`.

Exact command: `bash reports/cintra-de-oliveira-tavora-campello2015-ffht-8-complexity/recipe.sh`. Environment pins are in `evidence/environment-pins.txt`; original-artifact inspection is in `evidence/original-attempt.log`; both sandbox run logs are in `evidence/pass1.log` and `evidence/pass2.log`.

Paper source: [arXiv:1502.00277v1](https://arxiv.org/abs/1502.00277), Section 3.3 and Table 2. The registered claim and tolerance were not changed.
