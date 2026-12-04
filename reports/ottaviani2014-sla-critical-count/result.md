# Ottaviani et al. (2014): real critical-point count

**Verdict: blocked.** No claim value was produced. The registered value is 19, but `ours` remains null.

## Claim

Section 1, Example 2 of *Exact Solutions in Structured Low-Rank Approximation* reports 19 real critical points (39 total) for the weighted rank-one approximation problem with its displayed 3×3 matrices. The registered tolerance is zero because the claim is an exact integer count. The matrices are explicit in the [official arXiv v3 HTML](https://arxiv.org/html/1311.2376v3). The queue claim and tolerance are unchanged (queue commit `3f5f30a9e66986c17da284c4c8ed0f13fb9d4cb9`).

## Original artifact

The registered arXiv source archive contains the paper source, not a runnable author program, and the entry records no author software repository or code commit. No paper code was run; the original attempt is `not-possible` for that reason.

## Reimplementation attempt

I wrote a symbolic rank-one objective using the two matrices printed in Example 2. In the first chart, SymPy 1.14.0 computed a zero-dimensional, 35-polynomial grevlex Groebner basis. Converting it to lex order did not finish; I stopped the process after 4m07s when it reached about 3.1 GiB RSS near the sandbox memory cap. A reduced two-variable system eliminated the three factor variables symbolically, but did not produce a root list in about 4m30s. The chart also does not establish coverage of critical points whose pivot entry is zero. A fetch-only check found no pip distribution for `phcpy`.

Because there is no complete real-root isolation or chart-boundary coverage, the paper's 19 is not entered as our value. The exact commands, pins, observations and implementation are in `evidence/solver-attempt.log` and `impl/count.py`.

## Next action

On a later rerun wake, run a sandbox-compatible solver that isolates all real roots of the full critical system, including chart boundaries, and verify the full count of 39 as well as the real count of 19. Until then the result remains blocked and unmeasured.
