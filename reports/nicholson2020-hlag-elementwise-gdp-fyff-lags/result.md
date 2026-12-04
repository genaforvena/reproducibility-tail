# Nicholson HLag elementwise GDP/FYFF claim

## Disposition: blocked

The registered claim is that the fitted elementwise HLag^E_40 model includes exactly two FYFF lagged components in the GDP251 forecasting equation. The author script `code/Application/FRED/mediumlarge.R` selects 40 series beginning `GDPC1, CPIAUCSL, FEDFUNDS, PPIACO`; its current bundled data supplies 238 rows. The queue's cost note describes 195 quarters. The current artifact does not establish that the registered identifiers and sample correspond to the series and observations in this script.

After two compatibility edits in the scratch copy of the authors' source, the focused `HVARELEM` fit completed twice in the sandbox. Its `betaPred` was 40x161. The first equation's four coefficient positions for the third selected series were all zero in both passes. The second pass explicitly set `OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1`. This confirms the measurement for the script's current `GDPC1`/`FEDFUNDS` panel but cannot resolve the registered series/sample identity, so the registered `ours` stays null.

Original artifact attempts and failed setup/compiler attempts are preserved in `evidence/original-attempt-1.log` through `evidence/original-attempt-6.log`. Focused attempts 4 and 5 preserve the missing-global failures; focused attempts 6 and 7 preserve the two successful candidate measurements. Details and exact commands are in `evidence/attempts.md`.

The result is blocked pending scout reconciliation of the paper's GDP251/FYFF labels and the 195-quarter window against the pinned source and its bundled data. See `note-to-scout.md`. No claim value or tolerance was edited.
