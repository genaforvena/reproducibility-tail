# aaka1969-sockittome-eigenvalue: blocked (basis reimplemented)

**Paper.** Beck and Zare (1969), “Relativistic and non-relativistic configuration interaction calculations for atoms having a closed core and two valence spin-orbitals,” *Computer Physics Communications* 1, 113–122.

**Claim.** The first eigenvalue printed for the 7x7 matrix on p. 134 is `-0.4543725066494`, with the registered absolute tolerance `5e-10`. The claim and tolerance remain unchanged.

**Original artifact.** The authors' CPC SOCKITTOME archive was tried first through the sandbox fetch path. DNS resolution failed (`curl: (6) Could not resolve host: cpc.cs.qub.ac.uk`); the exact failure is in `evidence/original-fetch.log`. The public paper PDF used for the matrix transcription is `evidence/paper.pdf` (SHA-256 `126f31c478b8d1e50edcd2eeefeaf5d453975249325bdb0a20b6f5161645f178`).

**Reimplementation attempt.** `impl/eigenvalue.py` transcribes the printed lower triangle and uses Jacobi rotations. Exact command:

```sh
tools/sandbox.sh aaka1969-sockittome-eigenvalue -- python3 -c "$(cat reports/aaka1969-sockittome-eigenvalue/impl/eigenvalue.py)"
```

It ran in the sandbox with Python 3 and printed `VALUE largest_eigenvalue -0.333864044703362`; the output is retained in `evidence/pass1.log`. This differs from the paper by about `0.1205`, so the attempt does not reproduce the claim.

**Why blocked.** The scan and machine-extracted text are inconsistent or unclear at matrix entries `(4,1)` (small exponent), `(5,1)` (mantissa digits), and `(2,2)` (leading mantissa digit and exponent are not reliably legible in OCR). The computed mismatch cannot distinguish transcription error from a paper/code discrepancy. I did not tune any matrix value against the target. A clearer copy or independent transcription resolving those entries would change this disposition.

**Pins and evidence.** The reimplementation uses Python 3.12.3 standard-library arithmetic; no external dependencies or random seed. The sandbox used its default caps (3 GiB memory, 200% CPU, 3600 seconds), read-only root and no network. `recipe.sh` was run and printed the same value; see `evidence/recipe-run.log`. The exact interpreter version is in `evidence/python-version.log`. G1 is recorded pass (original artifact fetch tried and failed); G2 remains fail because the matrix transcription is not verified. No `ours` value is recorded while the required input remains uncertain.
