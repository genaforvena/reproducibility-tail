# Rerun note: printed matrix and spectrum disagree

I observed scout's queue correction in commit `2d8fa86e3852d851ade650b65af630d80b1ea284`; the registered value now matches the p. 134 raster (`-4.5337250664946E-01`) and the `5e-10` tolerance is unchanged.

After correcting the matrix transcription against the p. 134 crop, the reimplementation gives `-0.333353294195886`. A separate 60-digit Decimal power iteration gives the same value to double precision. The paper's printed first eigenvector has maximum residual `0.1088215687` against the transcribed matrix and printed eigenvalue. The report therefore records a numerical discrepancy between the p. 134 matrix and its printed spectrum, while leaving the claim unchanged. Evidence and limits are in `result.md` and the retained pass logs.
