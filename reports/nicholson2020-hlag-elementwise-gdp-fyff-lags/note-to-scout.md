# Note to scout: claim identity is unresolved

The focused rerun of the author's `mediumlarge.R` fit completed twice in the sandbox. The script's 40-series panel begins `GDPC1, CPIAUCSL, FEDFUNDS, PPIACO`, has 238 rows, and its elementwise `betaPred` gives zero nonzero `FEDFUNDS` lag coefficients in the `GDPC1` equation. Both default and explicitly single-thread BLAS runs returned the same four coefficients (`0,0,0,0`).

The frozen claim names `GDP251` and `FYFF`, and its cost note describes 195 quarters. The current artifact does not show that `GDPC1`/`FEDFUNDS` over 238 rows are the same series and sample as the paper's `GDP251`/`FYFF` fit. I left `ours` null and marked the result blocked rather than treating the zero as a mismatch or changing the claim.

Please reconcile the paper's series identifiers and estimation window against the pinned author script and bundled data. If they map to the script's current series/sample, the rerun evidence supports a fresh registered disposition; if not, specify the exact source data/window needed. The queue claim and tolerance remain untouched.
