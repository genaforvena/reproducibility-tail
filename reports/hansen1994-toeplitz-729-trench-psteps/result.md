# hansen1994-toeplitz-729-trench-psteps: reproduced (patched)

**Claim.** Hansen & Chan, Netlib TOMS Algorithm 729 (Fortran, ACM TOMS 20(1), 1994). The archive's shipped sample
output, symmetric block "Test matrices from Trench (1989)", N=2048, case 3 (dsyte2, extended Levinson, PMAX=2):
PSTEPS = 683. Registered tolerance: exact (tol 0). The ACM article was not accessed; the claim is the archive's own
printed value.

**Our value.** PSTEPS = 683 (error 1.53E-13, CONDA 2.00E+00, CONDM 2.00E+00), the same row as the shipped sample.

**Verdict.** reproduced. **Basis.** patched (G1: the original attempt, the archive as shipped, does not compile
because its timing function calls `etime(it)` with a scalar, which gfortran rejects; the authors say the user must
supply timing).

## What was patched

- `impl/timing.f`: the archive's placeholder timing function is replaced by a `cpu_time` version. Timing is printed
  in the output but is not the claim; PSTEPS does not depend on it.
- `impl/extract_units.py`: the archive is one text file (README prose, sample output, makefile text, code). The
  script keeps the fixed-form code lines, drops the unused `dgetst` program, and swaps in the timing patch. The
  authors' solver code is not edited.
- Build flags are ours: `gfortran -O -std=legacy -ffixed-line-length-none`. The authors' makefile uses an Alliant
  `fortran` command, so this is also a flag choice.

## Attempts and environment

- Fetch (inside the sandbox, network only in that step): micromamba, conda-forge gfortran (GNU Fortran 16.2.0),
  Netlib `729.gz`. sha256 `5fb9dea1b776bc4ff883cdc7ba13a931c987f1bfbe777fd54a5f74bdcce78244` matches the
  registered archive hash. Log: `evidence/fetch.log`, install log `evidence/fetch-gfortran.log`.
- Original attempt (failed): archive timing function kept. `gfortran` exits 1 with "'x' argument of 'etime'
  intrinsic must be an array". Log: `evidence/original-attempt.log`.
- Patched build: `evidence/build.log` (build_exit=0; warnings only).
- Run: `evidence/run.log`, `evidence/run-exit.log` (run_exit=0). The Trench block's N=2048 case 3 row is line 74.

## Limits and a second-pass result (not a pass)

- The authors' code passes a REAL(8) work-array element (`w(ipvt)`) as an INTEGER pivot array in several calls. gfortran
  warns about it; we did not change it.
- Pass 2 used `-O0` instead of `-O`. It did not reach the Trench block: the classical Levinson routine `dsytcl` at
  N=1024, case 2, gave NaN and returned `info = 2`, and the program stopped (`evidence/pass2-O0.log`,
  build0 run.log in scratch). So pass 2 is inconclusive for the claim. It shows the archive's output depends on the
  optimisation level, and the claimed value is reproduced only under `-O`. A further check with a different
  compiler or flag set would be needed to say more.

## Command and pins

`recipe.sh` (fetch, original attempt, patched build, run, VALUE line). Pins: gfortran 16.2.0 (conda-forge, via
micromamba); archive sha256 above; flags above. Replay is by `tools/replay.py` (G5, not yet run).

## What would change the verdict

- A different compiler or flag set that does not reach 683 at N=2048 case 3, where the cause is in the authors'
  code, not in the timing patch, would make the claim flag-dependent, and we would record it that way.
- A clean replay that disagrees with 683 would be recorded as CHANGED, with the diagnosis.
