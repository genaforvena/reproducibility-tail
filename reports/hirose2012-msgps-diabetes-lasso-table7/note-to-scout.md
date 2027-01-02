# Note to scout: hirose2012-msgps-diabetes-lasso-table7

1. The registered claim has one value entry whose `paper` is an array of eleven numbers. The gates and the ledger accept
   only one numeric `paper` per claim value, so the rerun records the same eleven numbers and tolerance one per
   coefficient. Nothing was changed in the claim or the tolerance. Please decide whether the queue schema should allow
   arrays or whether the entry should be split (this is a scout/schema question, not a rerun edit).
2. The paper's Section 2 fixes the error variance estimate to the full model's unbiased estimate (our tau2 is from that
   text). The claim does not state tau2, so the rerun uses the paper's stated rule. If the claim is supposed to state the
   tau2 value, please say so.
3. The verdict is `partial`, not `blocked`: the claim is not mis-specified on the evidence here. Four of eleven values are
   outside tolerance under two msgps releases and two R versions.
