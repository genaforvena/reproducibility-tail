# polunchenko2013-ewma-exponential-sadd-z0: not reproduced under these conditions (reimplemented)

**Claim.** Table 4.1(a), row "EWMA z=0", gamma = 10^2, theta = 0.5: SADD = 17.7, absolute tolerance 0.1 (registered before the run).

**Our value.** SADD = 18.3045 at the ARL = 100 optimum (lambda = 0.2847, A = 2.1054). Difference +0.60, which is six times the tolerance.

**Verdict.** `not-reproduced (cause: other)`. Basis `reimplemented`: the paper has no code, so the integral equations (3.1)-(3.2) and the ARL series (3.7)-(3.8) were implemented from the paper text.

**Why we think the number is not a solver artefact.**
- The ARL side matches the paper's printed design. At lambda = 0.275 the ARL series gives A = 2.0714 for ARL = 100, which agrees with the printed A = 2.07.
- At that printed design our SADD is 18.27, not 17.7.
- A Nystrom solve of the ADD equation converges (N = 121 and 241 agree to 0.001).
- Two independent Monte Carlo passes with different seeds, at the optimum design, give 18.299 and 18.293 (standard error 0.024). Their ARL is 100.09 and 100.04. So the simulation of the same model agrees with the solver.
- At theta = 0 the SADD solver gives 104.92 against the ARL series 104.94, as it should.

**Cause.** Not determined. Either the paper's printed SADD is off, or the text does not state a convention that the table uses (for example how theta is parameterised or how lambda is optimised). This is a reading finding, and the tolerance has not been changed.

**Limits.** The reimplementation is the only method for SADD. The Monte Carlo is an independent check of the same model, not an independent paper implementation. A second, independent reimplementation of (3.2) by someone else would strengthen a not-reproduced verdict.

**Commands.** `bash reports/polunchenko2013-ewma-exponential-sadd-z0/recipe.sh` (runs `impl/sadd_ewma.py` and `impl/mc_check.py` through `tools/sandbox.sh`). Logs: `evidence/run-solver.txt`, `evidence/run-mc.txt`. The paper text used is `evidence/paper-section3-text.txt`.

**Pins.** Python 3 standard library only. The sandbox has no numpy. Monte Carlo seeds: 20130713/20130714 and 70710001/70710002.
