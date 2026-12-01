# Hamilton and James (1997): RANLUX

**Verdict: blocked.** The author's test output reproduced, but the archive combines the driver and library source in separate ranges with its reference output. The required multi-range source patch needs a paper check for G2, and the paper was not accessible during this rerun.

The first value for `RLUXGO(389,1,0,0)` was `0.94589490` on both clean executions, matching the registered `0.9458949` within `1e-8`. The claim and tolerance were not changed. The author's combined file first failed to compile after GNU Fortran 16.2.0 was installed in the sandbox. Details and preserved bytes are in `evidence/`; `recipe.sh` rebuilds and reruns the test through `tools/sandbox.sh`.

The source extraction joins two non-contiguous ranges, so it does not qualify for the method's single-range extraction exception. G2 remains unmet. Revisit only if a readable paper copy or a single-range artifact becomes available.
