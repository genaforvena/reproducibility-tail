# Xin and Zhu (2010): stochastic stepwise Table 2

## Claim and disposition

Section 2.4, Table 2 reports 99 selections of the weak signal x1 among 100 simulations at n=500 and alpha=0.15. The registered absolute tolerance is 3. The claim is **blocked** and no value was produced (`ours: null`), because the paper does not state the ST2 tuning parameter kappa used for these runs. Kappa controls the number of candidate groups assessed; Section 2.3 says it is selected from strength/diversity plots. Choosing it by comparing the result to Table 2 would tune against the claim.

## Artifact and evidence

The official arXiv v2 source archive was fetched through the fetch-enabled sandbox. Its SHA-256 is `0bfb4e4403ad38d7e2bcd83cc444291f35f937baa0fb2c59a08cfbac96cee294`; it contains TeX, bibliography, and PostScript figures, but no executable ST2E implementation. The archive listing and original-artifact assessment are in `evidence/original-attempt.log`. The PDF hash is `0cc003eb80a155454346f7ed9dfaa8fcd6d02ef70135b6bd7513c30d7f9bbd00`; extracted text and original TeX are retained in `evidence/paper.txt` and `evidence/main.tex`.

Section 1.3 (PDF text lines 108–134) specifies the motivating model and ensemble size B=300. Sections 2.1–2.2 (lines 320–416) define ST2, lambda=1/2 and kappa>1. Section 2.3.3 (lines 510–587) describes selecting kappa from strength/diversity plots. Section 2.4/Table 2 (lines 593–615) states alpha=0.15 and reports the n=500 weak-signal count, but not the kappa value used. The distinct tuning example in the TeX source is not the Table 2 experiment.

## Next evidence that could unblock

An author-published value of kappa for Table 2, or a companion artifact that fixes it, would allow a faithful rerun. Until then, the seed fixed by the queue is insufficient to define the random procedure. No run or result is claimed.
