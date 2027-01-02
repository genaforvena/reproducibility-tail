# schwartz2012-bessel-k0-table1a: reproduced (reimplemented)

**Paper:** C. Schwartz, "Numerical Calculation of Bessel Functions", arXiv:1209.1547 (v2), Table 1a.

**Claim (registered, not edited):** Table 1a, last row (1/h = 8), column K_0(z = 1.0) x 10 = 4.21024 43824 07082, i.e. K_0(1.0) = 0.421024438240708. Tolerance 1e-14 absolute.

**Paper value:** 0.421024438240708. **Our value:** 0.42102443824070823 (difference about 2e-16, inside tolerance).

**Verdict:** reproduced. **Basis:** reimplemented. No archive is linked. The paper's Appendix B listing was read only in structure (the HTML rendering gave no verbatim text here), so `impl/schwartz_k0.c` follows that structure. Original attempt: not possible (no runnable artifact).

## Choices not fixed by the text

- nu and z are read from argv, not from the listing's interactive scanf loop. This changes no arithmetic.
- Step sequence h = 2, 1, 1/2, ..., 1/128 (eight halvings), and the sum stops when term/sum <= 1e-20. Both follow the listing's structure as described in the paper text.
- Output is h*sum with no scaling. The x10 of the table column is applied when reading the table, not by the code.

## Convergence (context)

| 1/h | K_0(1.0) from the rerun |
|---|---|
| 1 | 0.42093651061485915 |
| 2 | 0.42102443651111415 |
| 4 | 0.42102443824070834 |
| 8 | 0.42102443824070823 (claim) |
| 16 | 0.42102443824070807 |

The 1/h = 4, 8 and 16 rows agree to about 1e-16, as the paper's table does. The 1/h = 1 and 2 rows differ from the table in the 5th-6th digit, and the table shows the same pattern (4.20936 51061 48591 and 4.21024 43651 11141 for 1/h = 1 and 2).

## Command and pins

- `reports/schwartz2012-bessel-k0-table1a/recipe.sh`: copies `impl/schwartz_k0.c`, builds with gcc 13.3.0 `-O2 -std=gnu11 -lm` in `tools/sandbox.sh`, and runs `./k0 0 1.0`.
- Source sha256: `evidence/source-sha256.txt`.
- Cost: under a second.

## Evidence

- `evidence/recipe-run.txt` (pass 1), `evidence/recipe-run-pass2.txt` (pass 2, identical to 16 digits), `evidence/build.txt`, `evidence/run-z1.txt`.
- Replay: not yet (G5 pending).
