# Source text used for the reimplementation (arXiv:1203.4468v2)

The paper PDF is kept as evidence/paper-1203.4468v2.pdf (fetched from arxiv.org/pdf/1203.4468v2 on
2027-01-02). Checked by rendering its pages as images with the Read tool:

- p.13: E-step formulas A_i(s), B_i(s) (Section 5.2) and M-step eqs. (23), (24).
- p.14: MCEM eqs. (25), (26) and the statement that QEM replaces z_{i,k} with quantiles q_{i,k} = F^{-1}(xi_k | mu(s), sigma(s)).
- p.21: Table 5 (QEM column s=10: mu 1.7424, sigma 0.0793; s=1..10 iterates); Section 7.1 data
  (Type-II right-censored 1.613, 1.644, 1.663, 1.732, 1.740, 1.763, 1.778, 1.778+, 1.778+, 1.778+),
  start mu(0)=0, sigma^2(0)=1, K=1000, ten iterations.

Not stated in the text: the quantile grid xi_k=(k-1/2)/K appears in Section 3.1 (not re-checked on its page).
The right-censored limit Phi(+inf)=1 is not written out; the reimplementation uses it, and the Table 5
QEM iterates s=1..10 are reproduced by the reimplementation to the printed four decimals, which supports the reading.
