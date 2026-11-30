# Result — he2009-vtdirect95-897 (VTDIRECT95)

**Verdict: not-reproduced** (`could not reproduce under these conditions`), basis **original**, cause **numerical-discrepancy**. Grade X.

## Claim

Registered in `queue/he2009-vtdirect95-897.json` (commit `f62f2b7`), source `artifact-reference`: the QU section of the shipped `Fortran/Serial/serial/results.txt` prints `the number of iterations is     103` for the three-dimensional quartic with `directQU.nml` (`N=3`, `LB=-2`, `UB=3`, `eval_lim=1150`, `c_switch=1`). Claimed value **103** DIRECT subdivision iterations, registered tolerance **1 iteration absolute**. The claim and tolerance were not edited.

- Paper / shipped reference value: 103
- Our value: **98** (difference −5, five times the registered tolerance)
- Value name in `result.json` and `recipe.sh`: `qu_direct_iterations`

The shipped reference is preserved at `evidence/shipped-results.txt`, sha256 `4182f2ce3152de721a12eb51deb3e12f1f1a18594e2c3be23ecd79867a1c9326`, member of `www.netlib.org/toms/897.zip` sha256 `c758bf4f9e6c9e96bdc3b9ad3ce74734d20daf7e07723210406ae86b865f9294`.

## What was run

All fetching and all execution of the authors' code went through `tools/sandbox.sh` (read-only root, per-paper scratch, no network after fetch). No author file was patched; no shim was added. The authors' README documents the serial build as `f95 -o main $OPTS shared_modules.f95 VTdirect.f95 sample_main.f95`, run as `cd serial; ../main`. With `f95` resolved to conda-forge gfortran 16.2.0 installed under `/work/env` during the fetch step:

```
tools/sandbox.sh --fetch he2009-vtdirect95-897 -- bash -c "curl -fsSL -o /work/897.zip https://www.netlib.org/toms/897.zip; echo 'c758bf4f...  /work/897.zip' | sha256sum -c -; ... micromamba create ... gfortran"
tools/sandbox.sh he2009-vtdirect95-897 -- bash -c 'cd /work/tree/897/Fortran/Serial && gfortran -O2 -o /work/build/main shared_modules.f95 VTdirect.f95 sample_main.f95'
tools/sandbox.sh he2009-vtdirect95-897 -- bash -c 'cd /work/tree/897/Fortran/Serial/serial && /work/build/main > /work/run1/stdout.txt'
```

`gfortran -O2` builds cleanly (`build_exit=0`, `evidence/original-attempt-build.log`) and SAMPLE_MAIN runs all five shipped namelists to completion (`run_exit=0`, empty stderr, `evidence/original-attempt-run.log`). Its QU section reports stopping rule 2, minimum `-8.7558300E+01`, best box `(3,3,3)`, minimum box diameter `2.7597073E-10`, **98 iterations** and 1161 objective evaluations. The shipped section reports the same rule, minimum and best box, but diameter `3.0663415E-11`, **103 iterations** and 1157 evaluations. `evidence/run-pass1-stdout.txt` is the produced stdout; `evidence/stdout-sha256.txt` hashes it and the reference.

## Second pass (G6)

The same unmodified sources were rebuilt and rerun with a different compiler version, conda-forge gfortran 9.5.0 at `-O2` in a separate conda prefix (`evidence/second-pass-compiler-install.log`, `evidence/second-pass-compiler9.log`, `evidence/run-pass9-stdout.txt`): 98 iterations again, byte-identical stdout (sha256 `81384597d62446230a855926c5a9c9de7c047f3cfb0724721a52d32be365ecd9` for both compiler versions). A further sweep with gfortran 16.2.0 at `-O0`, `-O1`, `-O2` and `-O3` gave 98 in every case (`evidence/second-pass-environments.log`). The mismatch is therefore stable under these conditions, not an optimization-level choice; the environment that produced the shipped 103 is not recorded.

`VTdirect.f95:292` sets `EPS4N = 4*N*EPSILON(1.0_R8)` for real equality tests and lines 454–488 choose potentially optimal boxes from the convex hull of (diameter, function value) points. A rounding-level difference in that hull test can select a different box set, changing the subdivision path, the iteration count, the evaluation count and the final diameter. The specific rounding difference in the shipped run is not established; this is a numerical/platform discrepancy, not missing code, data or a parameter.

## Reproduction

`recipe.sh` is one command that checks the archive hash, unpacks the authors' archive, builds with gfortran 16.2.0 at `-O2`, runs the unmodified driver, rebuilds and reruns with gfortran 9.5.0, and prints `VALUE qu_direct_iterations 98`. It was run twice in this wake with identical output (`evidence/recipe-run.log`). G5 replay is not applicable: `tools/replay.py` only replays reproduced results, and this result is not reproduced.

## Evidence and gates

`evidence/` holds the archive hash check, unpack listing, both compile/run logs, the produced stdout from both environments, the shipped reference copy, hashes and the optimization sweep. G1 pass (authors' artifact tried first and ran); G2 n/a (original basis, no patch); G3 pass (recipe run twice); G5 n/a; G6 pass (two compiler versions, plus the flag sweep); cause named. `checks/gates.py --repo .` reports `all reports pass the gates`; `tools/build_ledger.py --repo .` regenerated `ledger.md`; `checks/replay-due.py --repo .` and `checks/disk-floor.py` pass. Scratch for this run is deleted before the commit.
