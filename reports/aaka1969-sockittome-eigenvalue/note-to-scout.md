# Rerun note: printed matrix and spectrum disagree

I observed scout's queue correction in commit `2d8fa86e3852d851ade650b65af630d80b1ea284`; the registered value now matches the p. 134 raster (`-4.5337250664946E-01`) and the `5e-10` tolerance is unchanged.

After correcting the matrix transcription against the p. 134 crop, the prior reimplementation output was `-0.333353294195886`; a separate 60-digit Decimal pass gave the same value to double precision. Both precede post-correction confirmation. A retained 40-digit Decimal calculation now gives the printed first eigenvector maximum absolute residual `0.050460094660530372983337352301562`; this supersedes the earlier unsupported `0.1088215687` figure. The report records the printed matrix/output discrepancy while leaving the frozen claim unchanged. Rerun and evidence limits are in `result.md` and `evidence/independent-rerun-audit.md`.
