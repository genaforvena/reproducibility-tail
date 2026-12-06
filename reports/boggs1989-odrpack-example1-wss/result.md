# ODRPACK Example 1 rerun

**Verdict: reproduced** (basis `original`). The authors’ ODRPACK 2.01 TEST driver produced the registered Example 1 final weighted sum of squares, 7.53263957E-04, within the fixed absolute tolerance 5e-13.

The original sandbox build first stopped because `gfortran` was absent (exit 127). After installing micromamba 2.10.0 and GNU Fortran 16.2.0 inside the sandbox, the unmodified authors’ sources compiled and the test completed. Two clean recipe passes agreed. The authors’ four source files and the reference `test.txt` match the registered SHA-256 hashes.

See `recipe.sh` for the rebuild command and `evidence/` for the source hashes, environment pins, original failed attempt, full test reports and reference output.
