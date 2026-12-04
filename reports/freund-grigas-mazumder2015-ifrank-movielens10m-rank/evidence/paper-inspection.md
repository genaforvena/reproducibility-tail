# Paper inspection: MovieLens10M method/value mismatch

Source inspected: [arXiv HTML, version 1](https://arxiv.org/html/1511.02204v1), accessed 2026-12-04. The registration targets Table 3, MovieLens10M, relative optimality gap 10^-2, rank 79, and labels the method IF-(0,infinity).

Evidence from the paper:

- Section 4, method list (HTML lines 381–388): IF-(0,1) is Algorithm 3 with away steps and gamma1=0, gamma2=1; IF-(0,infinity) is separately defined with gamma1=0, gamma2=infinity.
- Section 4, dataset paragraph (HTML lines 456–457): MovieLens10M has m=69,878, n=10,677, 10^7 observed entries, and delta=2.59; the paper says it tested the method linked to IF-(0,1) and benchmarked against regular Frank-Wolfe.
- Table 3 (HTML lines 460–467): its headers identify the compared columns as Frank-Wolfe and IF-(0,1). At gap 10^-2 the IF-(0,1) column reports 14.73 minutes and rank 79.
- Section 4, rank definition (HTML line 403): rank counts singular values larger than 10^-6.

The paper therefore supports rank 79 for IF-(0,1), not for the distinct IF-(0,infinity) variant registered in the queue. No algorithm was run, no dataset was fetched, and no numeric value was generated. This finding is limited to the cited v1 paper and Table 3; it does not establish a rank for IF-(0,infinity).
