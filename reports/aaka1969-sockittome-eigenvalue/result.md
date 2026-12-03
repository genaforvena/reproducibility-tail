# aaka1969-sockittome-eigenvalue: blocked (basis reimplemented)

**Paper.** Beck and Zare (1969), “Relativistic and non-relativistic configuration interaction calculations for atoms having a closed core and two valence spin-orbitals,” *Computer Physics Communications* 1, 113–122.

**Claim.** The first eigenvalue printed for the 7x7 matrix on p. 134 is `-0.4543725066494`, with the registered absolute tolerance `5e-10`. The claim and tolerance remain unchanged.

**Original artifact.** The authors' CPC SOCKITTOME archive was tried first through the sandbox fetch path. DNS resolution failed (`curl: (6) Could not resolve host: cpc.cs.qub.ac.uk`); the exact failure is in `evidence/original-fetch.log`. The public paper PDF used for the matrix transcription is `evidence/paper.pdf` (SHA-256 `126f31c478b8d1e50edcd2eeefeaf5d453975249325bdb0a20b6f5161645f178`).

**Reimplementation attempt.** `impl/eigenvalue.py` transcribes the printed lower triangle and uses Jacobi rotations. Exact command:

```sh
tools/sandbox.sh aaka1969-sockittome-eigenvalue -- python3 -c "$(cat reports/aaka1969-sockittome-eigenvalue/impl/eigenvalue.py)"
```

It ran in the sandbox with Python 3 and printed `VALUE largest_eigenvalue -0.333864044703362`; the output is retained in `evidence/pass1.log`. After source-based matrix corrections, further diagnostic sandbox outputs are in `evidence/pass2-transcription-check.log` and `evidence/pass3-transcription-check.log`; these differ from the printed spectrum and are not accepted as values because the implementation remains unvalidated.

**Why blocked.** A direct 300 dpi rendering of paper p. 134 reads the first printed eigenvalue as `-4.5337250664946E-01` (about `-0.45337250664946`), while the immutable registered claim is `-0.4543725066494`, a difference of about `0.001` versus tolerance `5e-10`. This claim discrepancy is recorded for the scout in `note-to-scout.md`; the queue claim and tolerance were not edited. Visual review also found transcription errors in the matrix, including entries `(4,1)`, `(5,1)`, `(4,2)`, `(4,4)`, `(6,3)`, `(5,5)` and `(6,5)`. Those were corrected in the implementation from the rendered page, but the diagnostic sandbox value still does not match the printed spectrum, so the matrix/eigensolver path is not yet validated. Prior outputs are retained, and no `ours` value is recorded.

**Pins and evidence.** The reimplementation uses Python 3.12.3 standard-library arithmetic; no external dependencies or random seed. The sandbox used its default caps (3 GiB memory, 200% CPU, 3600 seconds), read-only root and no network. `recipe.sh` ran before the later transcription corrections; its output is in `evidence/recipe-run.log`. The later diagnostic runs used the same sandbox command with the corrected source and are retained in `evidence/pass2-transcription-check.log` and `evidence/pass3-transcription-check.log`. The exact interpreter version is in `evidence/python-version.log`. G1 is recorded pass (original artifact fetch tried and failed); G2 remains fail because the matrix/eigensolver path is not yet validated. No `ours` value is recorded.
