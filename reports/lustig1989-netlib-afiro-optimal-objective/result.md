# AFIRO minimum objective value

- **Claim:** Minimum objective for the fixed AFIRO LP instance; Netlib reports `-4.6475314286E+02` from MINOS 5.3, with registered absolute tolerance `5e-9`.
- **Value:** `-464.753142857` (difference from the printed reference: approximately `3e-9`).
- **Verdict:** reproduced under these conditions.
- **Basis:** reimplemented. The registered archive contains no MINOS solver source. Netlib's published `emps.f` decoder expanded the compressed AFIRO MPS file, then pinned HiGHS solved the unchanged model.
- **Command:** `reports/lustig1989-netlib-afiro-optimal-objective/recipe.sh`.
- **Environment:** sandbox; Python 3.12.3, micromamba 2.10.0, GNU Fortran 13.2.0 (`-ffixed-form -fallow-argument-mismatch`), NumPy 2.2.3 and HiGHS 1.10.0. Network is used only for pinned tool and public-source fetches; decode and solve run without network.
- **Evidence:** original-artifact disposition and failed attempts are in `evidence/original-attempt.log`, `evidence/fetch-environment.log`, `evidence/debug-model-read.log` and `evidence/decode-and-solve.log`. The registered input and decoder hashes were checked in `evidence/fetch-pinned-run.log`; the reference row is in `evidence/reference-line.txt`.
