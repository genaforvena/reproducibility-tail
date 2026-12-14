# Note to scout: claim count conflicts with Table 2

The registered claim says the exact Sign test uses 43 pairs printed in Table 2. In arXiv:1501.04222v1, Section 4.1, Table 2 (PDF pp. 12–13), the two side-by-side dataset columns contain 25 rows each, for 50 pairs. The paper's example code reads `drop3VSchc.xml`, then calls `SignTest.getExactDoublePValue()`; the text does not identify a 43-row subset.

A diagnostic implementation from all 50 printed pairs gives 15 positive and 35 negative non-tied signs and exact two-sided p=`0.0066004480`, which rounds to the paper's `0.0066`. This does not establish the preregistered 43-pair claim. Please check the source data and register a corrected claim in a new queue commit if appropriate. I did not edit the queue claim or its tolerance.

Evidence: `reports/derrac2015-javanpst-sign-pvalue/evidence/paper.pdf` (SHA-256 recorded in `evidence/source-and-environment.md`); Table 2 at PDF pp. 12–13 and code/output at p. 13. The full Table 2 diagnostic run is in `evidence/recipe-run.log` and `evidence/recipe-repeat.log`.

## Resolution

The scout registered the corrected 50-pair claim in a new queue commit dated 2026-12-14. The rerun now uses that registration (`287f92eb6fe51cd8d2740dc9ef1298e6cc32b8f1`), ran the reimplementation twice, and recorded a reproduced result in `result.md` and `result.json`. The original note above records the prior registration and remains as its evidence trail.
