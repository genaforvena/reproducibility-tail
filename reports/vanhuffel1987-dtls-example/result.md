# Van Huffel DTLS example

- Claim: first component of the TLS solution `X(*,1)` for the fixed 6-by-4 matrix in Netlib `dtls-doc`, sections 9.2–9.3.
- Shipped reference: `0.500254D+00`; run value: `0.500254`; tolerance: `5e-7`.
- Verdict: reproduced. Basis: patched. The artifact includes the DTLS routine and a documented driver, but no directly buildable example. The report's free-form driver transcribes the documented call and parameters from section 9.1. LINPACK `dsvdc`/`dqrdc` and BLAS were resolved as the documented dependencies; Netlib source bytes and compiler package pins are in `evidence/`.
- Original attempt: direct build of the documented driver and supplied DTLS source failed at link time because the separate LINPACK and BLAS routines were unavailable in the original source bundle. The failed link output is retained in `evidence/original-attempt.txt`; corrected run output is `evidence/run-pass2.txt`.
- Fidelity check: driver dimensions, `MODE='X'`, `SDEV=1.0D-04`, `TOL2=1.0D-04`, input matrix and result extraction follow `dtls-doc` sections 9.1–9.3. The only source normalization removes Netlib's terminal DOS EOF byte before compilation; `evidence/encoding-check.txt` confirms one terminal byte and no embedded EOF bytes in each affected source.
- Command: `bash reports/vanhuffel1987-dtls-example/recipe.sh`; all paper source execution is via `tools/sandbox.sh`.
