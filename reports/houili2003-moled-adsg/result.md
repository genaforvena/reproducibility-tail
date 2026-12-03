# MOLED rerun

## Claim

Section 6, Test run, pp. 119–121: the default three-layer case converges at 20 V on step 60000 and prints total current `j = 0.457749E+001` (4.57749). Registered absolute tolerance: 0.000005.

## Result

**Verdict: could not reproduce under the clean GNU Fortran runs (cause: nondeterminism). Basis: original.** The authors' unmodified Fortran 90 source compiled and completed with the default namelist. The first run from the unpack directory printed the registered value exactly. A second clean unpack and three additional clean `-O4` builds/runs printed `0.457721E+001`; a clean `-O0` run printed the same value. The repeated value differs from the paper by 0.00028, 56 times the registered tolerance. The difference between the one matching run and subsequent runs was observed with the same archive, source, input, and GNU Fortran version; its source-level trigger is unknown. The initial match is retained as counter-evidence.

## Command and environment

The recipe fetches the published CPC/Mendeley v1 archive, checks ZIP SHA-256 `33ff8674e1c3987a4b1ea7bc74e1677b9a7c7293aa00e2f2ae51b969192be395`, extracts the authors' unchanged files, installs GNU Fortran 16.2.0 in the sandbox, then runs `gfortran -O4 -o moled.exe moled_modules.f90 moled.f90` and `timeout 180s ./moled.exe < default_nlist` in the archive directory. Environment recorded: GNU Fortran (conda-forge gcc 16.2.0-7), micromamba 2.10.0. All fetch/build/run commands use `tools/sandbox.sh`; no paper files were modified.

Evidence: `evidence/archive-sha256.txt`, `evidence/gfortran-version.txt`, `evidence/micromamba-version.txt`, `evidence/pass1.stdout`, `evidence/pass1.stderr`, `evidence/clean-o4.stdout`, `evidence/clean-o4.stderr`, `evidence/repeat-o4-1.stdout`, `evidence/repeat-o4-2.stdout`, `evidence/repeat-o4-3.stdout`, `evidence/o0.stdout`, `evidence/o0.stderr`, `evidence/replay-o4.stdout`, `evidence/replay-o4.stderr`, and the final full clean recipe output in `evidence/recipe-run.log`. The archive and extracted source are not retained; the recipe recreates them.
