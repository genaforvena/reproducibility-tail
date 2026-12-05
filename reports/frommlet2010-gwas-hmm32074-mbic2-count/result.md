# Frommlet et al. (2010): hmm32074-S mBIC2 selection

**Verdict: blocked.** The registered value is 11 SNPs, but the upstream marker set cannot be reconstructed from the paper's stated inputs and filters. No value for the registered mBIC2 claim was produced.

## Claim

Section 4, Table 2, row hmm32074-S with population dummy variables: mBIC2 selects 11 SNPs (absolute tolerance 0.5). The claim and tolerance remain unchanged from `queue/frommlet2010-gwas-hmm32074-mbic2-count.json`, registered against queue commit `2f5b6da000f0b756dcd772e4b994e1f3289e593c`.

## Evidence and attempts

The paper states MAF > 0.05, 2,698,476 SNPs before identity filtering and 2,145,627 afterward. It says all available HapMap Phase II SNPs were used because the Stranger candidate list was unavailable. It does not identify a release, the sample frame for MAF, how missing calls enter allele frequency, or whether missing values are normalized when deciding that markers are identical. See `evidence/paper-v1.txt` around lines 867–870 and `evidence/filter-attempt.txt`.

The queue entry links no separate authors' code artifact; the original attempt is therefore recorded as not possible. Public HapMap Phase II r24 and GEO GSE6536 inputs were fetched and pinned for diagnostics. The 210-person pooled MAF pass yielded 2,614,119 markers / 2,520,018 exact genotype vectors; the 270-person pass yielded 2,658,862 / 2,577,047. Neither reproduces both paper counts. These are diagnostic results, not the registered claim's value. No model search was run and no filter was tuned to the paper's counts. Exact commands, environment limits, failures, and output are recorded in `evidence/filter-attempt.txt`; source checksums and sample-join validation are in `evidence/source-sha256.txt` and `evidence/source-validation.txt`.

## What is missing

A published source must identify the HapMap snapshot and the MAF sample frame plus missing-call and identity semantics well enough to reconstruct both intermediate counts. Without those inputs, continuing to model search would choose an unregistered analysis path. The bounded next action is to resume only if such source evidence is found; otherwise this claim remains unmeasured. No recipe is recorded because the registered output cannot be computed under the documented specification.
