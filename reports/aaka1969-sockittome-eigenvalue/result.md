# Rerun result: aaka1969-sockittome-eigenvalue

## Verdict

**not-reproduced** (cause: numerical-discrepancy), basis **reimplemented**.

The registered first eigenvalue is `-0.45337250664946`, with absolute tolerance `5e-10`. The p. 134 matrix, transcribed entry by entry, yields `-0.333353294195886`. The absolute difference is `0.120019212298574`, far outside tolerance. A separate 60-digit Decimal pass confirms the result. The paper's own printed first eigenvector also has a maximum residual of `0.1088` against the transcribed matrix and printed eigenvalue, so the p. 134 test output appears internally inconsistent.

We could not reproduce the printed eigenvalue under these conditions: the authors' archive was unavailable, and the paper-based reimplementation of its printed matrix disagrees with the reported spectrum.

## Claim and registration

- Source: Beck and Zare (1969), p. 134, “TEST RUN OUTPUT,” first value after “EIGENVALUES OF 7 X 7 MATRIX FOLLOW.”
- Registered value: `-0.45337250664946`; absolute tolerance: `5e-10`. The claim and tolerance were not edited by rerun.
- Queue commit: `2d8fa86e3852d851ade650b65af630d80b1ea284`.
- The retained crop `evidence/eigenvalues-raster-crop.png` reads `-4.5337250664946E-01`.

## Original artifact and basis

The authors' CPC SOCKITTOME archive was tried first through the sandbox fetch path. The endpoint failed DNS resolution (`curl: (6) Could not resolve host: cpc.cs.qub.ac.uk`); see `evidence/original-fetch.log`. The public PDF is retained as `evidence/paper.pdf` (SHA-256 `126f31c478b8d1e50edcd2eeefeaf5d453975249325bdb0a20b6f5161645f178`). Because the original archive could not be fetched, the basis is `reimplemented`.

`impl/eigenvalue.py` transcribes the 28 printed lower-triangle entries from the p. 134 matrix crop and mirrors them to form the symmetric matrix. The page crop is `evidence/matrix-raster-crop.png`; the claim, matrix and parameter transcription come directly from the paper's printed test run. The implementation uses Jacobi rotations and independently checks the result with shifted power iteration. Both yield `-0.333353294195886` in double precision.

## Passes and cross-check

1. **Double precision, Python 3.12.3:** `recipe.sh` runs `tools/sandbox.sh aaka1969-sockittome-eigenvalue -- python3 -c "$python_code"`. It prints `VALUE largest_eigenvalue -0.333353294195886`. Evidence: `evidence/pass7-final-recipe.log`. The cross-check inside the implementation compares Jacobi diagonalization with shifted power iteration and raises if they differ by more than `1e-12`.
2. **Different numerical environment:** the same printed entries were evaluated by an independently implemented shifted-power iteration using Python `Decimal` at 60-digit precision, in a separate sandbox invocation. Exact command: `python_code=$(cat reports/aaka1969-sockittome-eigenvalue/impl/eigenvalue.py); tools/sandbox.sh aaka1969-sockittome-eigenvalue -- python3 -c "$python_code" --decimal`. It prints `-0.333353294195885900314754785786681728206288841531952561229527`. Evidence: `evidence/pass5-decimal.log`.

The p. 134 first eigenvector, transcribed from the printed column, has a maximum absolute residual of `0.1088215687` under the printed eigenvalue and matrix. This retained diagnostic supports the matrix/spectrum discrepancy; it does not supply the computed value. The original, earlier transcription and intermediate diagnostic outputs remain in `evidence/` as negative results.

## Environment and evidence

- Runtime: Python 3.12.3 standard library only; no external dependencies or random seed.
- Sandbox: `tools/sandbox.sh`, default caps (3 GiB memory, 200% CPU, 3600 seconds), read-only root, no network during runs.
- Exact reproducible command: `bash reports/aaka1969-sockittome-eigenvalue/recipe.sh`.
- `G1`: pass (original fetch attempted and failed; log retained).
- `G2`: pass (matrix entries and test inputs checked against paper p. 134; independent numerical cross-checks agree).
- `G3`: pass (repeat recipe output agrees).
- `G5`: not applicable to this non-reproduced result.
- `G6`: pass (second numerical-environment pass confirms the mismatch).

The original paper may contain an error in the matrix, the listed spectrum, or its test-run association; this rerun does not determine which printed element is wrong. The result is limited to the published p. 134 matrix and output under the stated reimplementation.

## Transcription follow-up (2026-12-16)

Visual inspection found one supported correction: raster entry `(6,1)` is `+5.0997761006E-02`, not the earlier `+5.0997761004E-02`; the implementation now records the raster value. The diagonal entries remain as transcribed, with sum `-5.01670545264`. The full page raster reads both printed trace and eigenvalue sum as `-5.016707552685E+00`, while the OCR note misreads the trace as `-5.016101552615E+00`. The printed eigenvalue list was not clear enough for a reliable sum in this inspection. The earlier outputs and verdict have not been revalidated for the corrected entry; the sandbox rerun and trace check are pending a GREEN disk-floor signal. See `evidence/transcription-audit.md`; all original pass logs remain unchanged.
