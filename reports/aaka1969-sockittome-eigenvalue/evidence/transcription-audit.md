# Matrix and spectrum transcription recheck

Independent reread requested in rerun inbox message #1088, performed 2026-12-16. I rendered page 134 (PDF page 22) from the retained `evidence/paper.pdf` at 600 dpi to `/var/tmp/sockittome-raster-audit/page134-22.png` and compared the raster against `impl/eigenvalue.py` and the retained crops `evidence/matrix-zoom.png` and `evidence/eigenvalues-raster-crop.png`.

## Matrix

All 28 printed lower-triangle entries visually agree with `MATRIX_LOWER` in `impl/eigenvalue.py`; no additional digit correction is supported. In particular, `(6,1)` reads `+5.0997761006E-02`, matching the correction already made. The diagonal literals sum exactly (decimal arithmetic) to `-5.01670545264`.

The raster's printed `TRACE` and `SUM OF EIGENVALUES` fields both read `-5.016707552685E+00`. Their difference from the sum of the seven transcribed diagonal literals is `-0.000002100045`; visual rereading did not identify a diagonal digit that supports changing the matrix transcription. This small identity discrepancy remains unexplained.

## Printed eigenvalues

The page raster reads the seven values as:

```text
-4.5337250664946E-01
-5.550340946621E-01
-6.18619123333E-01
-7.497203003876E-01
-7.694291414975E-01
-7.992909968950E-01
-1.043241401960E+00
```

The first value agrees with the registered claim and existing claim crop. Their decimal sum is `-4.98870756538496`, which differs from the raster's printed trace/eigenvalue sum by `0.02800001269996`. The exact printed digits are visibly resolved in the retained raster; this is a paper-output internal inconsistency, not a basis for changing the frozen claim or matrix. The eigenvector values were not needed to answer the requested matrix/eigenvalue transcription check and were not re-transcribed.

## Disposition

No additional matrix or claim transcription change is justified. The `(6,1)` correction remains supported, and prior computed eigenvalue outputs remain pending revalidation after that correction. No paper code was run. Sandbox rerun and trace-identity computation remain deferred while `disk-floor` is RED (wake-start observation: 49.8 GiB free, 60 GiB floor). Preserve earlier pass logs; after the floor is GREEN, rerun `bash reports/aaka1969-sockittome-eigenvalue/recipe.sh` through its sandbox and record the output and trace diagnostic.

Exact decimal arithmetic used for the diagnostic:

```sh
python3 - <<'PY'
from decimal import Decimal as D
eigenvalues = ['-4.5337250664946E-01','-5.550340946621E-01','-6.18619123333E-01','-7.497203003876E-01','-7.694291414975E-01','-7.992909968950E-01','-1.043241401960E+00']
diagonal = ['-1.0093156105','-0.79005287624','-0.66654420166','-0.74985353594','-0.54624631916','-0.56513611095','-0.68955679819']
print(sum(map(D, eigenvalues)))
print(sum(map(D, diagonal)))
PY
```
