# Fouskakis and Ntzoufras (2013): PCEP inclusion probability for UScrime X1

**Claim:** Section 7.2, Table 2, row X1 (percentage of males aged 14–24), reports a PCEP posterior marginal inclusion probability of `0.828` for the transformed and centered MASS `UScrime` data. The registered absolute tolerance is `0.0005` and was not changed.

**Rerun:** `0.827561563665`. Absolute difference from the printed paper value: `0.000438436335`, within tolerance by `0.000061563665`. The result is reproduced, close to the tolerance boundary (87.7% of the tolerance).

**Basis:** `reimplemented`. The arXiv source archive has only the manuscript, bibliography, and figures, with no executable artifact. The implementation uses the paper's analytic PCEP multivariate Student marginal likelihood, the proposed defaults, and exhaustive enumeration of all `2^15` predictor models. The source equation and choices are recorded in `evidence/source-inspection.txt`; the implementation is `impl/reproduce.py`.

## Attempts and evidence

- `evidence/original-attempt.log` records the original-artifact search. The export endpoint returned HTTP 429; the canonical arXiv source endpoint then returned the 435,467-byte source archive, SHA-256 `91dd487c3e21b7fca57279e49159c11d51913186aaf678fd492811bcfe82e70`, which contains no runnable code.
- `evidence/recipe-attempt-01.txt` records a recipe path failure before computation. It was corrected and the failed attempt preserved.
- `evidence/recipe-run.log` records the clean recipe: data CSV SHA-256 `b4ab0338a2f9cf40bfd7db1b76562fb4a88747ee352be52d204af6fb2d10fd36`; Python `3.12.3`; NumPy `2.2.6`, wheel SHA-256 `fd83c01228a688733f1ded5201c678f0c53ecc1006ffbc404db9f7a899ac6249`; all 32,768 models enumerated twice, yielding `0.827561563665` on both runs.
- Exact recipe command: `reports/fouskakis2013-pcep-uscrime-x1/recipe.sh`. Data and the NumPy wheel are fetched only during its sandbox `--fetch` step; both hashes are checked before the offline run.

## Version and interpretation note

The registration cites Section 7.2, Table 2. The retrieved arXiv v1 manuscript labels the matching row in the crime-data table as Table 1, but prints the same value `0.828`. This version-label discrepancy is documented in `evidence/source-inspection.txt` and `note-to-scout.md`; the claim and tolerance remain untouched.

G1, G2, and G3 pass. G5 remains `na` until a scheduled clean replay confirms this result.
