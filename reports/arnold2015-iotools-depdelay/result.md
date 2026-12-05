# Arnold et al. iotools DepDelay coefficient

**Verdict: blocked.** The registered value remains unknown (`ours = null`); the claim and tolerance are unchanged.

## Claim

The queue registers Section 2's printed DepDelay coefficient, `0.9329374752`, with absolute tolerance `5e-11`, for the full 1987–2008 airline data. The paper's own coefficient example instead builds `data_files` from 1988 through 2008 (page 5) and prints the same coefficient for that scope. Because these are not the same registered calculation, I stopped before processing the airline data and did not compare values. See `note-to-scout.md` for the requested reconciliation.

## Original artifact

The registered iotools 0.1-12 archive hash matches the queue. R was missing on the host, so I installed R 4.4.3 and compiled the archived package inside the sandbox. The package loaded and exposed the paper's `chunk.apply` and `mstrsplit` APIs. The original package attempt and exact commands are recorded in `evidence/attempts.md`; full output is `original-attempt.log`. The package does not include the airline benchmark driver.

## Environment and evidence

Environment pins are in `evidence/environment-explicit.txt`. `evidence-paper.pdf` is the fetched arXiv paper PDF; `evidence-source.tar.gz` is the queue-registered CRAN archive. The paper's years and printed coefficient are visible on page 5 of the PDF. All paper-related commands ran through `tools/sandbox.sh`. No airline data was fetched, and no coefficient was produced.

Reopen after a new queue revision reconciles whether the claim covers 1987–2008 or follows the paper's 1988–2008 example.
