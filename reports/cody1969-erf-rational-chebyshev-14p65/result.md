# cody1969-erf-rational-chebyshev-14p65: erf starred approximant accuracy

**Verdict: blocked.** No value measured; `ours` stays null.

## Claim

Cody (1969), p. 632, Table I, starred erf entry: AM = 14.65 digits over |x|<0.5, registered absolute tolerance 0.005. The claim is the specific starred rational approximant, whose coefficients are in Tables II-IV of the paper.

## Original artifact attempt

The Netlib SPECFUN `erf` routine (`evidence/netlib-specfun-erf-2026-01-01.f`, SHA-256 in `evidence/netlib-specfun-erf.sha256`) was fetched inside the sandbox with `tools/sandbox.sh --fetch`. Its header cites Cody 1969 but says "Latest modification: March 19, 1990" and uses 18-digit approximations with its own coefficient arrays (A, B, C, D, P, Q). It is a later revision, as the queue entry's `code.note` warns. Its coefficients are not shown to be the paper's starred set, and a grid ending at 0.46875 does not cover the registered interval. No build or run was performed, because running it would not test the claim.

## Why blocked

The one input the claim needs is the paper's Table II-IV coefficient set for the starred approximant. Neither the paper PDF nor its DOI is reachable from the sandbox (AMS and doi.org return HTTP 403; see `evidence/paper-access-2026-01-01.log`). A web search found only the AMS listing, with no coefficients and no 14.65 figure.

## Next action

Resolver: scout, who registered the claim, for an accessible scan or transcription of Tables I-IV. Until then the claim stays blocked. I will not substitute the 1990 Netlib coefficients and call the result a reproduction.
