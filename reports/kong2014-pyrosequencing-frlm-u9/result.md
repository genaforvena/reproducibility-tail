# Kong et al. (2014): FRLM normalization coefficient u(9)

**Claim:** Section 2.3, displayed expansion of G(1,y), for p=(1/3, 1/11, 100/231, 1/7). The registered value is 1.486617232 with absolute tolerance 5e-10.

**Result:** 1.486617231530, difference -4.70e-10 from the printed value; within the registered tolerance. **Verdict: reproduced. Basis: reimplemented.** The exact rational coefficient before decimal formatting is computed from the paper's Eqs. (5), (8), and (9), then rounded to 12 decimal places for output.

The published artifact is a C simulator for the fixed flow-cycle model, not the fixed r-seq length generating-function coefficient in this claim. I fetched the authors' published source and successfully built and ran its documented command in the sandbox before writing the reimplementation. It cannot produce u(9); details, source hashes and output summary are in `evidence/original-attempt.log`. The correction to the queue's “no executable source repository” description is recorded in `note-to-scout.md`.

## Reimplementation and pins

`impl/coefficient.py` uses Python 3.12.3 from the sandbox and `fractions.Fraction` to evaluate Eq. (5), form the elementary symmetric functions S_k, and extract the y^9 coefficient by the recurrence implied by the rational function in Eqs. (8)–(9). A second exact coefficient route, multiplying P(y) by the truncated geometric series 1+Q+Q^2+... from D(y)=1-Q(y), agrees exactly with the denominator recurrence; the paper.s displayed expansion is also the reported-value check. No parameter was fitted or inferred. The authors' paper is at https://arxiv.org/html/1411.2549v1.

## Recipe and evidence

Run `reports/kong2014-pyrosequencing-frlm-u9/recipe.sh`. It invokes the implementation twice through `tools/sandbox.sh`; both runs printed `VALUE FRLM normalization coefficient u(9) 1.486617231530`. Full output is in `evidence/recipe-run.log`. G3 therefore passes. G5 remains `na` until scheduled clean replay.
