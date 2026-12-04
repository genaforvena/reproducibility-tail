# Rerun result: Castruccio, Huser, and Genton Reich–Shaby efficiency

## Verdict

**Blocked (unstated parameter).** The registered claim concerns a 1,000-experiment stochastic estimate. The queue entry says the paper does not publish the random seed used for those experiments, while the seed `1` in the registration was selected by the scout. Under the rerun contract, a newly selected seed cannot stand in for the paper's unstated seed. No numerical result is claimed, and `ours` remains null.

## Claim

The frozen queue claim is Section 4.2, Table 1, Reich–Shaby model, `tau=0.1`, `alpha=0.3`, `q=2`: alpha-hat root relative efficiency 76%, tolerance 5 percentage points. The queue registered seed 1 and says it was selected by the scout because the paper's seed was not published. The queue entry was last committed in `85dfbc10fd3fb32c7ce46a514b42bb8a2ab8a524`.

## Original artifact and execution

The queue records that no executable source archive was identified and that the method is described in the paper. The original attempt is therefore `not-possible`; no author code was run. No implementation was written because the missing seed is required to reproduce the reported stochastic experiment. There was no sandbox command, runtime environment, or numerical output. The evidence for the missing seed and absent archive is the frozen registration at `queue/castruccio-huser-genton2015-reich-shaby-rre-alpha-q2.json`.

Recipe: `bash reports/castruccio-huser-genton2015-reich-shaby-rre-alpha-q2/recipe.sh`. It prints the recorded blocker; it does not run a paper computation.

## Gates

- G1: not applicable — the registration identifies no runnable author artifact; original attempt outcome is `not-possible`.
- G2: not applicable — no implementation or patch was made.
- G3: not applicable — blocked before computation.
- G5 and G6: not applicable to this blocked result.

The disposition changes only if an authoritative paper source or published author artifact establishes the random seed used for the reported experiment.
