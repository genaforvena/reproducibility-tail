# Maruhn et al. (2014): Sky3D, 16O static-grid binding energy

**Verdict: blocked.** The run at the registered conditions produced -118.6918 MeV, 0.0008 MeV from the registered -118.691 MeV and outside the fixed 0.0005 MeV tolerance. The registered citation says there is an accompanying data table, but the author paper source has only a plotted curve and axis labels; it does not print that number or support the stated 0.001 MeV precision. See `note-to-scout.md`. The claim and tolerance remain unchanged. Basis: `patched` (test-input force and grid were set to the registered conditions; no Fortran source was changed).

## Claim

- Quantity: 16O binding energy with SkI3 at 0.5 fm grid spacing and a 24 fm box.
- Paper value: -118.691 MeV; registered absolute tolerance: 0.0005 MeV.
- Diagnostic output: -118.6918 MeV at the final reported iteration. This is retained as evidence, not used as a claim value because the cited paper source does not establish the numeric oracle.

## Original attempt and patch

The registered commit is `5fbc7163703fa2fcdba11c8bcef2f01f0d87cc9b`. The v1.0 tag resolves to the registered author commit `c938132895491bc1e40bb480b1e25601689f01aa`. The first original build failed because gfortran was absent; the authors' supplement explicitly requires gfortran, so gfortran 16.2.0 plus FFTW 3.3.11, LAPACK 3.11.0 and make 4.4.1 were installed under the sandbox scratch prefix through a fetch step. The documented redirected invocation then failed because `main3d.f90` opens a file literally named `for005`, while the supplement tells the reader to redirect `for005.static`. A `for005` symlink made the supplied 1 fm SV-bas test run complete at -116.63 MeV.

For the registered figure conditions, the test input was copied and changed to SkI3 and 48 points per axis at 0.5 fm. The paper states the box is held at 24 fm; the supplement supplies the O16 initialization and static-iteration settings. No source file was altered. The 0.5 fm SV-bas control returned about -116.61 MeV, confirming that the force change was material. Run outputs and the explicit conda package pins are in `evidence/`.

## Exact run

The command is `bash reports/maruhn2014-sky3d-aesw/recipe.sh`. It fetches the registered source commit and pinned compiler libraries during `--fetch`, builds with the authors' Makefile, applies the documented test inputs plus the registered SkI3/grid settings in scratch, and prints one `VALUE` line. The paper run is deterministic. A second clean pass was not used to resolve the claim-source defect; G3 is `na` for this blocked result.

## Evidence

- `evidence/original-build-failed.log`: first G1 build failure (missing compiler).
- `evidence/original-run.stderr`: documented invocation failure (input filename mismatch).
- `evidence/original-1fm.stdout` and `evidence/original-1fm.conver.res`: shipped 1 fm SV-bas case after the filename workaround.
- `evidence/registered-grid.stdout`: 0.5 fm SV-bas control.
- `evidence/registered-skI3.stdout` and `evidence/registered-skI3.conver.res`: registered force/grid run; final energy -118.6918 MeV.
- `evidence/conda-explicit.txt`: resolved package URLs and versions. Source commit and generated archive hash are in `evidence/source-archive.sha256`.
