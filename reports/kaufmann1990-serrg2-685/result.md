# Kaufman and Warner (1990), SERRG2 shipped reference

## Claim

Example 1, order 2, mesh 33, uniform maximum solution error: shipped value `0.0015` with registered absolute tolerance `0.000005`. The row is fixed at `(2, 5, 1)` in `queue/kaufmann1990-serrg2-685.json`; the queue entry was not changed.

## Outcome

The original Netlib archive could not be compiled as one source unit: it concatenates the test and example drivers with their input and output text. Compiling the example driver's code with the solver and leaving the authors' source untouched then failed because `STKDMP` calls `FRMATI` as a subroutine while the same file declares `INTEGER FUNCTION FRMATI(IWIDTH)`. Its comment says the function returns the width and sets `IWIDTH` (archive lines 6499–6518).

The patched run compiled with GNU Fortran 16.2.0 and printed `1 2 33 0.150D-02`; this is `0.0015`, matching the shipped reference. The recipe ran twice and emitted `VALUE Example1_order2_mesh33_uniform_max_error 0.0015` both times.

**Verdict: blocked. Basis: patched.** The source-level API correction is not a build-only patch, so G2 requires a check against the paper's text. The paper text was not available in the permitted local sources for this wake; therefore the numerical match is retained as an observation but not accepted as a reproduced result. The registered value and tolerance remain unchanged.

## Reproduction details

- Original attempt: compile the archive as received with `gfortran -std=legacy -fallow-argument-mismatch`; it fails on the concatenated data/program layout. The separated, unmodified example compile also fails at `FRMATI`. See `evidence/original-attempt.log` and `evidence/original-separated-compile.log`.
- Patch: `impl/prepare.py` selects the solver and example code from the archive and corrects the `FRMATI` function invocation and declaration, following the routine's own signature and comment. This is a source patch, not a build-only or single-range extraction patch.
- Exact recipe: `bash reports/kaufmann1990-serrg2-685/recipe.sh`.
- Environment: conda-forge GNU Fortran 16.2.0-7 (`gfortran 16.2.0`); flags `-std=legacy -fallow-argument-mismatch`.
- Input: the registered example row in fixed-width `3I5` form followed by the driver's `0,0,0` terminator; no other example row was run.
- Archive: `https://netlib.org/toms/685.gz`, SHA256 `db8ae3b2c41913ead5ff83d0be7d2cefe41e489b3bb6c4a648e62fa0b626b0ec`.
- Reference bytes: `evidence/shipped-sample-output.txt`, SHA256 `0d5a8299c0550a3d0df9b193c772ce33bbb0ddd4647da3b0fdc7845c6415c89d`.
- Produced output: `evidence/run.txt`; compiler output: `evidence/build.log`; fetch and environment pin: `evidence/fetch-and-pins.log`.
- Queue commit: `389862ac5626e48c9b8aafa30eb48c8cbb61b637`.

## Gates

G1 pass (original artifact attempted and failure preserved); G2 fail (paper check not established); G3 pass (two recipe runs gave the same value); G5 and G6 not applicable while blocked. A paper-text check that validates the source correction and parameter interpretation would change the G2 disposition.
