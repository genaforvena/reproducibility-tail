# Paper evidence

Source: N. D. Gagunashvili, “CHICOM: A code of tests for comparing unweighted and weighted histograms and two weighted histograms,” arXiv:1105.1288v3, https://arxiv.org/pdf/1105.1288 (PDF pp. 4, 7; Section 2 Eq. 6 and Section 3 Test 1).

Search-indexed paper text for Section 3, Test 1:

| Input | Values |
| --- | --- |
| AEX | 11.0000, 58.0000, 234.0000, 102.0000, 95.0000 |
| ERAEX | 11.0000, 58.0000, 234.0000, 102.0000, 95.0000 |
| NEV | 500 |
| AMC | 30.0000, 119.0000, 439.0000, 182.0000, 230.0000 |
| ERAMC | 30.0000, 119.0000, 439.0000, 182.0000, 230.0000 |
| NMC | 1000 |
| NCHA | 5 |
| MODE | 1 |

The immediately following output is STAT 4.7391, NDF 4, IFAIL 0, p-value 0.3151. Section 2 Eq. 6 defines the normalized-weight statistic; Eq. 7 takes the median over the leave-one-bin-out forms. The paper states that for unweighted histograms W_ji equals the count and r_ji=1 (Section 2, p. 3). For this test the summed objective is equivalent to minimizing sum_i (AEX_i^2/NEV + AMC_i^2/NMC)/p_i - (NEV+NMC), subject to probabilities summing to one. The minimizer is proportional to the square root of each coefficient, giving the implementation in impl/chicom_test1.py.
