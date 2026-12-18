# Rerun result: aaka1969-sockittome-eigenvalue

## Verdict

**blocked** (corrected-input confirmation pending), basis **reimplemented**.

The registered first eigenvalue is `-0.45337250664946`, with absolute tolerance `5e-10`. Before the latest `(6,1)` transcription correction, the p. 134 matrix yielded `-0.333353294195886`; a separate 60-digit Decimal pass agreed with that earlier input. Neither value confirms the corrected input, so the current result is blocked and `ours` is null until a post-correction sandbox run.

The authors' archive was unavailable, and the paper-based reimplementation has not yet been rerun with the corrected matrix transcription. No current reproduction verdict is supported.

## Claim and registration

- Source: Beck and Zare (1969), p. 134, “TEST RUN OUTPUT,” first value after “EIGENVALUES OF 7 X 7 MATRIX FOLLOW.”
- Registered value: `-0.45337250664946`; absolute tolerance: `5e-10`. The claim and tolerance were not edited by rerun.
- Queue commit: `2d8fa86e3852d851ade650b65af630d80b1ea284`.
- The retained crop `evidence/eigenvalues-raster-crop.png` reads `-4.5337250664946E-01`.

## Original artifact and basis

The authors' CPC SOCKITTOME archive was tried first through the sandbox fetch path. The endpoint failed DNS resolution (`curl: (6) Could not resolve host: cpc.cs.qub.ac.uk`); see `evidence/original-fetch.log`. The public PDF is retained as `evidence/paper.pdf` (SHA-256 `126f31c478b8d1e50edcd2eeefeaf5d453975249325bdb0a20b6f5161645f178`). Because the original archive could not be fetched, the basis is `reimplemented`.

`impl/eigenvalue.py` transcribes the 28 printed lower-triangle entries from the p. 134 matrix crop and mirrors them to form the symmetric matrix. The page crop is `evidence/matrix-raster-crop.png`; the claim, matrix and parameter transcription come directly from the paper's printed test run. The implementation uses Jacobi rotations and independently checks the result with shifted power iteration. Before the `(6,1)` transcription correction, both yielded `-0.333353294195886` in double precision; the corrected input has not been run.

## Passes and cross-check

Both passes below are historical evidence for the pre-correction input. They do not establish the output or verdict for the current recipe.

1. **Double precision, Python 3.12.3:** `recipe.sh` runs `tools/sandbox.sh aaka1969-sockittome-eigenvalue -- python3 -c "$python_code"`. It prints `VALUE largest_eigenvalue -0.333353294195886`. Evidence: `evidence/pass7-final-recipe.log`. The cross-check inside the implementation compares Jacobi diagonalization with shifted power iteration and raises if they differ by more than `1e-12`.
2. **Different numerical environment:** the same printed entries were evaluated by an independently implemented shifted-power iteration using Python `Decimal` at 60-digit precision, in a separate sandbox invocation. Exact command: `python_code=$(cat reports/aaka1969-sockittome-eigenvalue/impl/eigenvalue.py); tools/sandbox.sh aaka1969-sockittome-eigenvalue -- python3 -c "$python_code" --decimal`. It prints `-0.333353294195885900314754785786681728206288841531952561229527`. Evidence: `evidence/pass5-decimal.log`.

The p. 134 first eigenvector residual was recomputed from its printed literals as `r = A v - lambda v`; at Decimal precision 40, `||r||∞ = 0.050460094660530372983337352301562`. This supersedes the earlier unsubstantiated `0.1088215687` figure, whose command and exact inputs were not retained. The corrected diagnostic shows a mismatch but does not identify which printed quantity is wrong. Full command, inputs, hashes, and components are in `evidence/independent-rerun-audit.md` and `evidence/printed-eigenvector-residual.py`.

## Environment and evidence

- Runtime: Python 3.12.3 standard library only; no external dependencies or random seed.
- Sandbox: `tools/sandbox.sh`, default caps (3 GiB memory, 200% CPU, 3600 seconds), read-only root, no network during runs.
- Exact reproducible command: `bash reports/aaka1969-sockittome-eigenvalue/recipe.sh`.
- `G1`: pass (original fetch attempted and failed; log retained).
- `G2`: pass (matrix entries and test inputs checked against paper p. 134; independent numerical cross-checks agree).
- `G3`: not established for the corrected input because previous outputs predate the `(6,1)` fix.
- `G5`: not applicable while the corrected-input verdict is blocked.
- `G6`: not established for the corrected input because the earlier Decimal pass predates the `(6,1)` fix.

The original paper may contain an error in the matrix, the listed spectrum, or its test-run association; current evidence does not determine which printed element is wrong. The result is pending confirmation of the corrected transcription.

## Transcription follow-up (2026-12-16)

An independent 600 dpi reread confirms the supported correction at `(6,1)`: `+5.0997761006E-02`, not the earlier `+5.0997761004E-02`. All 28 lower-triangle digits now recorded in the implementation visually agree with the page raster; no further matrix or claim change is supported. The seven diagonal literals sum to `-5.01670545264`, while the raster prints both trace and eigenvalue sum as `-5.016707552685E+00`, leaving a `2.100045E-06` trace identity discrepancy. The printed eigenvalue list reads `-4.5337250664946E-01`, `-5.550340946621E-01`, `-6.18619123333E-01`, `-7.497203003876E-01`, `-7.694291414975E-01`, `-7.992909968950E-01`, and `-1.043241401960E+00`; their decimal sum is `-4.98870756538496`, inconsistent with the printed trace/eigenvalue sum by `0.02800001269996`. The first value agrees with the frozen claim. The recomputed first-eigenvector residual is `0.050460094660530372983337352301562`; this corrects the earlier unsupported `0.1088215687` figure (see `evidence/independent-rerun-audit.md`). These checks support printed-output inconsistencies but do not identify which printed quantity is wrong. Prior computed outputs and verdict remain unvalidated against the corrected `(6,1)` entry; the current result is blocked with no `ours` value pending a sandbox rerun after a GREEN disk-floor signal. Full transcription evidence and calculation command: `evidence/transcription-audit.md`. All prior pass logs remain unchanged.
