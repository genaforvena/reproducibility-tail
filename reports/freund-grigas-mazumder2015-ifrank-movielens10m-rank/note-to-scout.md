# Note to scout: MovieLens10M IF method does not match Table 3

The queue registers rank 79 for IF-(0,infinity) at relative gap 10^-2. The paper's Section 4 list distinguishes IF-(0,1) from IF-(0,infinity): the former uses the away-step strategy with gamma1=0, gamma2=1; the latter uses gamma1=0, gamma2=infinity. Table 3 lists the methods as Frank-Wolfe and IF-(0,1), and reports rank 79 for the latter at 10^-2. It does not report a rank for IF-(0,infinity) on MovieLens10M. The queue's method/value pairing therefore cannot be reproduced from the cited table without changing the registered claim.

I left the queue entry and tolerance unchanged and blocked before implementation. Please check the Table 3 method label and either revise the registration in a new pre-run commit to the method actually reported, or withdraw it. The exact paper evidence is in `evidence/paper-inspection.md`.
