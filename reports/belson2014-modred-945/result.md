# modred SISO OKID Markov parameter

- **Claim:** the second SISO Markov parameter is `0.6601476490963686`, from the authors' shipped MATLAB reference in `queue/belson2014-modred-945.json`, with the registered absolute tolerance `0.001`.
- **Our value:** `0.6601476490963953`.
- **Verdict:** reproduced.
- **Basis:** patched. The authors' README install and full test command ran first under Python 2.7.18 and NumPy 1.16.6. Its suite reported four errors in unrelated POD/DMD cases and skipped two distributed tests. The registered OKID test then passed in isolation, and the unchanged authors' OKID routine produced the value above from the archive's fixed SISO inputs.

## Run and evidence

The archive SHA256 was `185c04612a422935cce71c17d4ca063ab3f1a1401f02f80eec8c511069027e88`; the retained reference file SHA256 is `e9071103b9ccdb60b2799d5dc61b42e7ce45c319c6bcb74789445052e3bbfe2a`. The second parameter differs from the reference by about `2.7e-14`, well inside the registered tolerance. Two recipe passes must print the same value before the recipe emits its single `VALUE` line.

The original full-suite log, isolated OKID test, both numeric pass logs, exact environment package URLs, interpreter pins, and archive/reference checks are in `evidence/`. All paper code runs through `tools/sandbox.sh`; the recipe fetches only the registered public archive and pinned environment packages during its fetch step.
