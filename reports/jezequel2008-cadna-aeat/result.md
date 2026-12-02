# CADNA Hilbert determinant: result

**Paper:** Fabienne Jézéquel and Jean-Marie Chesneaux, “CADNA: a library for estimating round-off error propagation,” *Computer Physics Communications* 178(12), 933–955 (2008), DOI [10.1016/j.cpc.2008.02.003](https://doi.org/10.1016/j.cpc.2008.02.003).

## Verdict

- **Verdict:** `reproduced`
- **Basis:** `patched` (build-only). The archive’s documented full configure path rejects GNU Fortran 13.2.0 on x86_64 because it has no matching assembler selection. The shipped `examples/Makefile.in` target `ex3` builds the authors’ unchanged Fortran source without the CADNA library. Three source manifests show no changes before or after the build.
- **Claim:** Section 5.3, Example 3 reports determinant `0.3028594438809703D-64` for the size-11 Hilbert matrix, Gaussian elimination without pivoting, IEEE double precision, rounding to nearest. Registered value `3.028594438809703e-65`, absolute tolerance `1e-67`.
- **Our value:** `3.0264393827182188e-65` (`0.3026439382718219D-64`). Absolute difference is about `2.1551e-68`, or 21.6% of the registered tolerance.

## Original attempt and workaround

The artifact README says to configure, build and run the seven examples. The first sandbox attempt failed because gfortran was missing. The contract-required fetch phase installed gfortran 13.2.0 and GNU make 4.4.1 from conda-forge. The next documented configure attempt detected the compiler, then stopped: on x86_64 `configure.ac` only selects the authors’ assembly file for `ifort` or `f95`, not gfortran. The full CADNA library therefore could not be configured on this compiler.

The claim’s `ex3` program does not call CADNA. Its shipped Makefile target compiles `examples/ex3.f90` using the authors’ flags and prints the determinant. This target compiles without editing the archive. `verify_sources.py record` compares all three manifests; the archive SHA-256 is pinned in the queue’s `code.archive` metadata. The archive itself is not included because the CPC license says “DO NOT distribute.”

## Reproduction command

    reports/jezequel2008-cadna-aeat/recipe.sh

The recipe fetches the published archive and pinned toolchain in the sandbox fetch phase, verifies the archive hash, builds via the sandbox with networking disabled, runs the authors’ `ex3`, and prints one `VALUE` line. The paper’s matrix definition and algorithm description were checked against the shipped source: it initializes `amat(i,j)=1.d0/(i+j-1)`, performs elimination without row pivoting, and multiplies the pivots.

## Environment pins

- Archive: Mendeley Data `10.17632/gngr3v5ztr.1`, file `aeat_v1_0.tar.gz`, 566,495 bytes, SHA-256 `63fc418d97076f822443a35f89764fbda03e9408b24e1124e7d8101eaf66b8ed`.
- Fortran compiler: conda-forge gfortran 13.2.0; GNU make 4.4.1. Exact environment package versions and the failed initial attempt are in `evidence/environment-pins.txt` and `evidence/original-attempt.log`.
- Compiler flags: the authors’ `Makefile.in`, `-g -O0`, link `-lm`.

## Evidence

`evidence/recipe-pass1.log` and the clean replay log record the `VALUE` lines. `evidence/manifest.pre`, `manifest.mid`, and `manifest.post` are the source checks around the build; the computed build-only patch record is in `result.json`. `evidence/original-attempt.log` preserves both configure failures and the successful authors’ target run.
