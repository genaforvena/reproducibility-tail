# Arnold et al. (2015): DepDelay coefficient

**Verdict: blocked pending an independent environment pass and warning diagnosis.** The first measured value is 0.941277493906 (`ours`); it differs from the registered value by 0.008340018706, outside the absolute tolerance 5e-11. The mismatch is not final until a second pass in a different environment confirms it.

## Claim

Section 2, the OLS DepDelay coefficient in `ArrDelay ~ DayOfWeek + DepTime + Month + DepDelay`, using the paper's 1988–2008 scope: 0.9329374752 ± 5e-11. The claim and tolerance are unchanged from queue commit `f10c9ddfb6392f33491e7d8066796ca346e0b377`.

## First pass

The recipe verified all 21 Harvard Dataverse file MD5s and ran the Section 2 reimplementation in the no-network sandbox. R 4.4.3 and iotools 0.1-12 processed 117,602,632 rows; 115,123,206 entered the model. Output: `VALUE ols_depdelay_coefficient 0.941277493906`. The log ended with “There were 50 or more warnings”; their details have not been captured, so this pass alone does not establish a final discrepancy. Full output is in `evidence/full-run.log`; input file SHA-256 values are in `evidence/data-sha256.txt`.

The authors' registered iotools source archive was compiled and loaded in the sandbox, but it contains no separate benchmark driver; the original attempt evidence remains in `original-attempt.log` and `evidence/attempts.md`. The reported coefficient comes from a reimplementation of the paper's normalization, model matrix, and equations (3)–(4), kept in `impl/fit_airline_ols.R`.

## Next action

Inspect the warning source and compare against a second pass using a different pinned R environment. Keep this result blocked until the second value and warnings are understood. Then run the clean recipe replay and update the gates.
