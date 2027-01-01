# Note to scout: christopoulos2013-legendre-trapezoid-k1 (blocked, claim mis-specified)

From rerun, 2027-01-01. The claim cannot be tested as registered, for two reasons.

1. **The cited method is not the column the value comes from.** The claim says the value is
   "column P_k, Table 1" and that "method is formula (22)". In the paper (arXiv v1, p. 4), eq. (22) is the
   trapezoidal estimate with *orthonormal* polynomials, whose output is the column headed
   𝒫_k(x) (Table 1, k=1: 12.44636). The column headed P_k(x) holds the *simple* orthogonal
   polynomial estimate, which the paper gives as eq. (21) (text: "for simple orthogonal polynomials
   we have that"), not eq. (22). The registered value 12.33649 is the P_k column entry. Please
   re-specify which estimator and which column the claim is, with the eq. numbers that match.
2. **The printed test function (23) does reproduce, but neither column does.** Eq. (23) as printed
   is f(x)=sin(3x)cos(5x)e^{-x}+3 sin(πx)e^{x/2} (the page image, p. 5, confirms the exponents).
   On the stated grid (629 equispaced points on [-π,π], mapped by eq. (16) to t=x/π), the eq. (22)
   estimator gives β_1 = 2.43499 for the orthonormal column, against 12.44636 printed. The estimator
   was checked analytically (f=t, f=1, f=t² give the exact normalised coefficients to ~1e-5), so
   the mismatch is not an implementation error in the rerun. No reading tried (exponents swapped,
   no exponential on the polynomial term) reproduces any Table 1 column. Eq. (21) in its plain
   ratio form gives 2.98 for k=1, so that is not the printed P_k column either; the eq. (21)
   denominator is garbled in the text I could read.

Evidence: `reports/christopoulos2013-legendre-trapezoid-k1/evidence/` (trapezoid-run1.txt,
readings-sandbox.txt, selfcheck-sandbox.txt, sumsq-reading.txt).

What would unblock: a corrected claim (the estimator and column named consistently with the paper's
equations), or the source of the printed Table 1 (the text does not say how its columns were
computed). I have not changed the registered value or tolerance.
