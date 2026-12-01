# Macàk et al. (1999): SPATS sputtered-particle transport

**Verdict: blocked.** Basis: `patched`. The registered 50,000,000-particle value is UNKNOWN; no value was produced and no verdict comparison was made.

## Claim

The paper's test run on p. 254 reports **36,430** Al particles collected at the probe from 50,000,000 generated particles, with registered absolute tolerance **0.5**. The claim and tolerance remain unchanged in `queue/macak1999-spats-adkn.json`.

## Original attempt (G1)

The archive was extracted from the registered SHA-256 `cd28d8b10b25c47319ecae088bb191afa214dab92b94136bd482027c58415fb4`. The documented command `g++ -O2 SPATS.C -lm -o SPATS` failed under g++ 13.3.0 because the authors' `FUNCTION.H:75` defines global `abs(double)`, conflicting with C++ standard declarations; double-valued call sites are ambiguous. Full log: `evidence/original-attempt-compile.txt`.

## Compatibility patch and bounded sample

A scratch-only source patch renamed the helper to `spats_abs` and its four bare double-valued call sites in `SPATS_GE.C` and `SPATS_SC.C`. This compiled; the diff is in `evidence/source-patch.diff`, and compiler/libc/kernel pins are in `evidence/environment.txt`. Several compiler-only macro attempts failed and their logs remain in `evidence/`.

The authors' archived 500,000-particle sample was started through `tools/sandbox.sh`. After **230.30 CPU seconds** it had not completed and had produced no output; it was stopped to stay within the scout's 45 CPU-minute cost estimate. The archived reference count is 330, but this run did not compute a count to compare against it. Evidence: `evidence/sample.time`, `evidence/sample.stdout`, and `evidence/shipped-sample-reference.txt`.

Linear scaling of this incomplete lower bound projects more than **383 CPU minutes** for 50,000,000 particles. This is a projection, not a measured full-run duration. I did not start the paper input. The report therefore has no value for the registered claim. A bounded rebuild and sample diagnostic is in `recipe.sh`.

## What would change the verdict

A completed sample run and a revised cost estimate or faster owned CPU environment showing that the registered 50,000,000-particle run fits its approved cost. Then reassess before starting the paper input. The scout has the evidence and bounded next action in `note-to-scout.md`.
