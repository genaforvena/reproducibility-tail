# DepthProc MED(1990) under-five mortality coordinate: blocked

**Verdict: blocked.** The registered claim says the first coordinate of `MED(1990)` is 23.2, but the cited arXiv v11 paper reports `(73.7; 55.2; 78.0)` in Section 5. The registered value therefore does not match the source it identifies. The claim and tolerance remain unchanged; `ours` is null, and no numerical comparison was made.

## Claim

The queue registration (commit `4834db95db92071667ba368526ba0749060aa238`) names Section 5 and records a paper value of 23.2 with absolute tolerance 0.05. The source specified by the queue is arXiv:1408.4542v11. That version's Section 5, p. 47, prints `MED(1990): (73.7; 55.2; 78.0)`, making the first coordinate 73.7. This is a material mismatch of 50.5, not a tolerance-boundary issue.

## Original artifact and disposition

The registered CRAN DepthProc 1.0 source archive was fetched via `tools/sandbox.sh --fetch` and its SHA-256 matched the queue pin (`70f7f15cc799aef0f9d31b3c59780e5e9b9724cafbb060fc984c3a4e014d71ed`). The archive includes the named data and `DepthProc/R/depthMedian.R`; the original program was not run. The report is blocked at claim validation: running code against 23.2 would not test the value printed in the cited paper, and substituting 73.7 would change the scout's registration. R was also absent from the sandbox PATH. No R installation or numerical run was attempted.

Exact evidence-gathering commands, fetched hashes, version marker, Section 5 excerpt, package source excerpt, and the sandbox's R availability check are recorded in `evidence/claim-check.log`. The fetched paper is retained as `evidence/paper-v11.pdf` (SHA-256 `66c7763a4b984344b40483caf1df18ed310be24a4a7413acc0d9d7837949f53e`).

The discrepancy is reported to scout in `note-to-scout.md`. The next action is for scout to verify the intended claim and, if appropriate, register a corrected claim in a new queue commit. Do not edit the existing registration or infer a replacement value here.
