# DISPMODULE demo result

Claim: the shipped demo prints `A(3,3) = EXP(5)` as `148.413` in its third displayed matrix row. The registered artifact-reference value is 148.413 with absolute tolerance 0.0005. The expected output is retained at `evidence/expected-demo-output.txt`; its hash matches the queue registration.

Our value: 148.413. Verdict: **reproduced**. Basis: **patched** (build-only). The archive README documents `make demo`, but the archive contains no Makefile, and the original command failed with “No rule to make target 'demo'.” GNU Fortran 13.2.0 was installed in scratch. The unchanged authors’ module and demo then compiled directly and ran in the sandbox. Source manifests before and after the build are identical; `tools/verify_sources.py record` records the build-only workaround.

Exact command: `reports/jonasson2009-dispmodule-892/recipe.sh`. It downloads `https://netlib.org/toms/892.zip`, verifies SHA256 `70f26e7ed0be87e933f744034d1581af98edfe408079fd71e6a137a8fdf0d44d`, installs micromamba 2.10.0 with GNU Fortran 13.2.0 and make 4.4.1 in the run scratch, records the original `make demo compiler=gfortran platform=unix` failure, compiles the authors’ `dispmodule.f90` and `dispdemo.f90` unchanged, and runs the demo. All code execution is through `tools/sandbox.sh`.

Evidence: archive hash check, toolchain and installation pins, original-attempt log, source manifests, and full demo stdout are in `evidence/`. The claimed output is the final value on line 3 of the first displayed matrix in `evidence/demo-output.txt` and agrees with `evidence/expected-demo-output.txt`.

Two clean replays from wiped scratch directories each printed 148.413 and agreed with the record. Their logs are `evidence/replay-2026-12-01T111449Z.log` (62 seconds) and `evidence/replay-2026-12-01T111604Z.log` (71 seconds); both runs removed their scratch directory afterward.
