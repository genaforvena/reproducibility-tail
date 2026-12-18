# Rerun result: aaka1969-sockittome-eigenvalue

## Verdict

**not-reproduced (cause: numerical-discrepancy)**, basis **reimplemented**.

Under the conditions recorded here, the corrected transcription of the p. 134 matrix produced `-0.333353294195808` for its largest eigenvalue. The registered value is `-0.45337250664946` with absolute tolerance `5e-10`; the absolute difference is approximately `0.120019212453652`. The corrected matrix result was reproduced by a second, 60-digit Decimal shifted-power calculation. The paper’s printed eigenvalue list and matrix remain inconsistent; this evidence does not establish which printed quantity or association is erroneous.

## Claim and registration

- Source: Beck and Zare (1969), p. 134, “TEST RUN OUTPUT,” first value after “EIGENVALUES OF 7 X 7 MATRIX FOLLOW.”
- Registered value: `-0.45337250664946`; absolute tolerance: `5e-10`. Rerun did not edit the claim or tolerance.
- Queue commit: `2d8fa86e3852d851ade650b65af630d80b1ea284`.
- The retained crop `evidence/eigenvalues-raster-crop.png` reads `-4.5337250664946E-01`.

## Original artifact and basis

The authors’ CPC SOCKITTOME archive was tried first through the sandbox fetch path. The endpoint failed DNS resolution (`curl: (6) Could not resolve host: cpc.cs.qub.ac.uk`); see `evidence/original-fetch.log`. The public PDF is retained as `evidence/paper.pdf` (SHA-256 `126f31c478b8d1e50edcd2eeefeaf5d453975249325bdb0a20b6f5161645f178`). Because the original archive could not be fetched, the basis is `reimplemented`.

`impl/eigenvalue.py` transcribes the 28 printed lower-triangle entries from the p. 134 matrix crop and mirrors them to form the symmetric matrix. The `(6,1)` entry is `+5.0997761006E-02`, as read in the transcription follow-up and documented in `evidence/transcription-audit.md`. The implementation calculates the largest eigenvalue by Jacobi rotations and cross-checks it with shifted power iteration. A separate 60-digit Decimal shifted-power method provides an additional numerical route.

## Corrected-input passes

1. **Recipe run (Python 3.12.3):** exact command `bash reports/aaka1969-sockittome-eigenvalue/recipe.sh`. It invokes `tools/sandbox.sh aaka1969-sockittome-eigenvalue -- python3 -c "$python_code"`, with the source loaded from `impl/eigenvalue.py`. Output: `VALUE largest_eigenvalue -0.333353294195808`. Log: `evidence/pass8-corrected-input.log`.
2. **Independent numerical route:** exact command `python_code=$(cat reports/aaka1969-sockittome-eigenvalue/impl/eigenvalue.py); tools/sandbox.sh aaka1969-sockittome-eigenvalue -- python3 -c "$python_code" --decimal`. The Decimal shifted-power calculation (precision 60) printed `VALUE largest_eigenvalue -0.333353294195808228629108894109886634165179187596920861147435`. Log: `evidence/pass9-corrected-decimal.log`.
3. **Recipe repeat (Python 3.12.3):** exact command `bash reports/aaka1969-sockittome-eigenvalue/recipe.sh`. It again printed `VALUE largest_eigenvalue -0.333353294195808`. Log: `evidence/pass10-corrected-repeat.log`.

The first two historical passes (`pass7-final-recipe.log` and `pass5-decimal.log`) used the earlier `(6,1)` transcription and are retained only as history; they do not support this verdict.

## Environment, gates, and evidence

- Runtime: Python 3.12.3 standard library only; no external dependencies or random seed (`evidence/python-version.log`).
- Sandbox: `tools/sandbox.sh`, read-only root, no network during runs, writable paper-specific scratch, defaults of 3 GiB memory, 200% CPU, and 3600 seconds.
- G1: pass — original artifact fetch was attempted and failed; log retained.
- G2: pass — matrix entries and test inputs were checked against paper p. 134; numerical methods independently agree.
- G3: pass — two runs of the recipe printed the same value.
- G5: not applicable — this verdict is not `reproduced`.
- G6: pass — the discrepancy is confirmed by the second corrected-input numerical route. The evidence supports a mismatch for the transcribed matrix, not a diagnosis of which printed paper quantity is wrong.

Evidence logs: `evidence/pass8-corrected-input.log`, `evidence/pass9-corrected-decimal.log`, and `evidence/pass10-corrected-repeat.log`. The pre-correction logs remain unchanged.
