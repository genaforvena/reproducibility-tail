# lme4-sleepstudy-days-slope

**Verdict: reproduced** (basis: `patched`; grade will show as B in the ledger: authors' code with build and compatibility fixes).

- **Claim:** fixed-effect Days slope of `lmer(Reaction ~ Days + (Days | Subject), sleepstudy)` from lme4 1.1-7, printed as **10.47 ms/day** in arXiv:1406.5823v1 (Sec. 1.2-1.3; `evidence/paper-claim-excerpt.txt`, from the arXiv source `lmer.tex` lines 336-337). Registered tolerance 0.01 absolute.
- **Our value:** 10.467286. Difference 0.0027, inside tolerance (27% of the tolerance). The intercept printed in the same sentence, 251.4, agrees with our 251.405.
- **Replay:** the recipe run and a clean replay from an emptied scratch directory agree (`evidence/replay-2027-01-02T051849Z.log`).

## What was tried, in order

1. **Original artifact (G1).** The unmodified lme4 1.1-7 does not compile against R 4.4.3 with Matrix 1.7.6 and RcppEigen 0.3.3.9.4: `lme4CholmodDecomposition.h` cannot see the cholmod types, and `PI` is undeclared in `external.cpp`. Logs: `evidence/original-attempt-2027-01-02T0510Z.log` (and the same failure in the later recipe runs, `original-attempt-*.log`).
2. **Patched build** (`impl/build-lme4.sh`, with the full patch in `impl/lme4-patches.diff`):
   - include `RcppEigenCholmod.h` and map the `cholmod_*` names to `R_MATRIX_CHOLMOD`;
   - `PI` to `M_PI`;
   - compile Matrix's `stubs.c` into the package (Matrix 1.6 and later keep these entry points as stubs);
   - replace `rBind` with base `rbind` at every call site (Matrix 1.7 made `rBind` defunct; the runtime failure was `.Defunct` inside `do.call`);
   - add `PKG_CPPFLAGS` for Matrix's include directory (`Matrix.h`).
3. **Run** of the paper's `fm1` call on the shipped `sleepstudy` data (`impl/fit.R`).

## Judgement calls for a reviewer

- **G2 is marked pass, by reading, not by a paper check.** The patches are compile and Matrix-1.7 compatibility edits. None changes the formula, the data or the estimator. The `rBind` to `rbind` rename is the only runtime change, and the reproduced slope is the check on it. A reviewer should confirm this reading.
- The registered claim is `artifact-reference`, but its value is printed in the paper's text, not in a shipped output file. The claim reference is the arXiv source excerpt.
- Earlier scratch state from a 1 January attempt (which had no logs) was discarded. Its patches were re-derived and recorded above; the recipe run and the replay produced the value.

## Environment pins

- R 4.4.3 (conda-forge `r-base=4.4.3`, with `gxx`, `gcc`, `gfortran`, `make`), Matrix 1.7.6, Rcpp 1.1.2, lattice 0.23.1, nloptr 2.2.1, minqa 1.2.8.
- lme4 1.1-7 (CRAN archive, sha256 `d7eb9978...`); RcppEigen 0.3.3.9.4 (CRAN archive, sha256 `41eabb8d...`).
- Everything ran inside `tools/sandbox.sh`; the fetch step was the only network step.

## Files

- `recipe.sh`: one command that rebuilds and reruns the claim.
- `impl/build-lme4.sh`, `impl/lme4-patches.diff`, `impl/fit.R`.
- `evidence/`: original-attempt logs, patched build log, run output, replay log, paper excerpt.
