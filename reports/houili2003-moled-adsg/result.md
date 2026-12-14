# MOLED rerun

## Claim

Section 6, Test run, pp. 119–121: the default three-layer case converges at 20 V on step 60000 and prints total current `j = 0.457749E+001` (4.57749). Registered absolute tolerance: 0.000005.

## Result

**Verdict: reproduced. Basis: original.** The authors' unmodified Fortran 90 source compiled and completed with the default namelist. The converged total current `j` at step 60000 is `0.457749E+001` (4.57749), matching the registered paper value within the fixed 0.000005 tolerance. Seven saved stdout files from the initial run, clean extraction, repeated `-O4` builds/runs, an `-O0` build/run, and the prior replay are byte-identical. The earlier mismatch was caused by the recipe parser advancing past the `j` row and recording `j_n_cs = 0.457721E+001`; the parser now selects the `j` row explicitly. The clean replay on 2026-12-14 returned the registered `VALUE` name and value and passed G5. An initial replay attempt is retained as a failed record: it exposed that the recipe's VALUE name also had to match the registered name exactly.

## Command and environment

The recipe fetches the published CPC/Mendeley v1 archive, checks ZIP SHA-256 `33ff8674e1c3987a4b1ea7bc74e1677b9a7c7293aa00e2f2ae51b969192be395`, extracts the authors' unchanged files, installs GNU Fortran 16.2.0 in the sandbox, then runs `gfortran -O4 -o moled.exe moled_modules.f90 moled.f90` and `timeout 180s ./moled.exe < default_nlist` in the archive directory. Environment recorded: GNU Fortran (conda-forge gcc 16.2.0-7), micromamba 2.10.0. All fetch/build/run commands use `tools/sandbox.sh`; no paper files were modified.

Evidence: `evidence/archive-sha256.txt`, `evidence/gfortran-version.txt`, `evidence/micromamba-version.txt`, `evidence/pass1.stdout`, `evidence/pass1.stderr`, `evidence/clean-o4.stdout`, `evidence/clean-o4.stderr`, `evidence/repeat-o4-1.stdout`, `evidence/repeat-o4-2.stdout`, `evidence/repeat-o4-3.stdout`, `evidence/o0.stdout`, `evidence/o0.stderr`, `evidence/replay-o4.stdout`, `evidence/replay-o4.stderr`, and the final full clean recipe output in `evidence/recipe-run.log`. The corrected clean replay and preserved failed parser-contract replay are linked from `result.json` under `replayed`. The archive and extracted source are not retained; the recipe recreates them.
