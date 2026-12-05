# Voutier normal quantile tail error

## Claim

Section 2.2.1 reports a maximum absolute error less than `2.458e-5` for its lower-tail approximation on `exp(-37^2/2) < p < 0.0465`. The registered tolerance is `5e-9` absolute. The computed supremum is at the upper endpoint; values just inside the open interval also exceed the reported bound.

## Result

**Could not reproduce under these conditions** (basis: `reimplemented`). The implementation from the paper's coefficients gives a maximum absolute error of `2.4660859816449943e-5`, about `8.11e-8` above the reported bound and outside the registered tolerance. A separate Java 17 pass using Acklam's inverse-normal rational approximation confirmed an error of `2.4661997630071042e-5` at the interior point `p=0.0464999999999535`; this alone exceeds the reported bound by `8.20e-8`.

The first implementation evaluates `Phi^-1(p)` by bisection on `erfc` and searches 20,001 points in the paper's `r` interval, refining every observed local maximum with golden-section search. It finds the supremum at `p=0.0465`. The separate Java check confirms the discrepancy at an interior point without relying on the first implementation's inverse-normal routine.

## Evidence and reproduction

- Exact source: `evidence/paper.pdf` (SHA-256 `5de210cf35fa2e81acd17db9591eb62844e8455e3fb6b6ba4e2d24ee4d2f0f62`); extracted text at `evidence/paper.txt`, Section 2.2.1.
- New implementation: `impl/quantile_error.py`, based on Section 2.2.1's rational coefficients; reference inverse uses Python 3.12.3 standard-library `math.erfc` and bisection.
- Exact recipe command: `bash reports/voutier2010-normal-quantile-tail-error/recipe.sh` (recipe invokes `tools/sandbox.sh voutier2010-normal-quantile-tail-error -- bash -lc 'set -euo pipefail; python3 --version; python3 /work/quantile_error.py'`). Two clean runs agree; output is retained in `evidence/python-pass-1.log` and `evidence/python-pass-2.log`.
- Independent confirmation command: `tools/sandbox.sh voutier2010-normal-quantile-tail-error -- bash -lc 'set -euo pipefail; javac /work/BoundaryCheck.java; java -cp /work BoundaryCheck'`, using OpenJDK 17.0.21 and a separate Acklam inverse-normal implementation. Output: `evidence/java-second-pass.log`.
- Original attempt: not possible because the paper's public arXiv artifact is a manuscript and no separate author code was linked or found; see `evidence/original-attempt.log`.
- Environment pins and source hashes: `evidence/environment-pins.txt`.

No claim or tolerance was changed. The authors' paper does not disclose enough to diagnose why its reported bound differs from the computed error.
