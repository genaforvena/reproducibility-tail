# Derrac et al. (2015): JavaNPST Sign test

## Claim

The current preregistered claim is the two-sided exact Sign-test p-value `0.0066` for all 50 paired DROP3 and CHC values in Table 2, with absolute tolerance `0.00005`. The current queue registration is commit `287f92eb6fe51cd8d2740dc9ef1298e6cc32b8f1`; the rerun did not edit the claim or tolerance.

## Result

**Reproduced** (`reimplemented`). The implementation computed `0.0066004480` from 15 positive, 35 negative, and 0 tied signs across 50 pairs. Its absolute difference from the paper's `0.0066` is `0.000000448`, within the registered tolerance.

## Original artifact and method

The authors' cited JavaNPST page was tried in a network-enabled sandbox fetch and timed out after five seconds with zero bytes; an earlier attempt returned HTTP 404. No author archive was obtained. This failed original attempt is retained at `evidence/original-attempt.log`.

The reimplementation uses the 50 values printed in Table 2 and the exact two-sided SignTest operation described in Section 4.1 (PDF pp. 12–13). `impl/SignTest.java` cites that source. This reproduces the printed number from the published table; it does not execute the unavailable JavaNPST artifact.

## Command, environment and evidence

Exact recipe command, run twice against the current registration:

```sh
rtk bash reports/derrac2015-javanpst-sign-pvalue/recipe.sh
```

The recipe stages and compiles the implementation and runs it only through `tools/sandbox.sh`. Both current-registration logs report `pairs=50 positive=15 negative=35 ties=0 n=50` and `VALUE javanpst_sign_exact_double_p_value 0.0066004480`:

- `evidence/current-registration-pass-1.log`
- `evidence/current-registration-pass-2.log`

The pinned environment is OpenJDK and `javac` 17.0.21.1 (`evidence/environment-pins.txt`). The retained paper PDF and method/source notes are under `evidence/`. G1, G2, and G3 pass; a clean replay of this result for G5 is still due.
