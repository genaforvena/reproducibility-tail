# Derrac et al. (2015): JavaNPST Sign test

## Claim

The preregistered claim is a two-sided exact Sign-test p-value of `0.0066` for 43 paired DROP3 and CHC values in Table 2, with absolute tolerance `0.00005`. The queue entry and tolerance were not edited.

## Result

**Blocked** because the registered input count does not match the cited paper table. Table 2 in arXiv:1501.04222v1 contains 50 pairs (25 rows in each side-by-side dataset column), not 43, and the paper does not identify a 43-pair subset. Therefore no value is recorded for the registered claim (`ours: null`).

As diagnostic evidence only, a reimplementation using all 50 printed pairs found 15 positive, 35 negative and 0 tied signs, with exact two-sided p=`0.0066004480`. This rounds to the paper's printed `0.0066`; it cannot be assigned to the preregistered 43-pair claim. The claim discrepancy is recorded in `note-to-scout.md` for correction in a new queue registration.

## Original artifact and method

A fresh sandboxed fetch of the cited JavaNPST author page timed out with zero bytes, so no author source archive was obtained. The failure is preserved in `evidence/original-attempt.log`. The diagnostic code in `impl/SignTest.java` transcribes Table 2 and computes the exact binomial sign-test tail. Two recipe invocations returned the same diagnostic p-value. This checks the published table output, not the unavailable JavaNPST implementation or the registered 43-pair input.

## Rebuild and evidence

Run `bash reports/derrac2015-javanpst-sign-pvalue/recipe.sh` from the repository root. It compiles and runs the Java implementation only through `tools/sandbox.sh`. The paper PDF, source hash, sandbox toolchain versions, exact command and output locations are recorded under `evidence/`.
