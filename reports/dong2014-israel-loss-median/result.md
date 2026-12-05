# Rerun result: dong2014-israel-loss-median

## Verdict

**reproduced**, basis **reimplemented**.

The registered median is 3,871 with absolute tolerance 0.5. The median of the 171 values transcribed from Appendix I, Figure 18 is 3,871, so the difference is 0 and within tolerance.

## Claim and source

The claim is the median of the 171 Israel paid claim amounts, with the two zero claims replaced by 0.01 as stated in Section 5. Section 5 locates the values in Figure 18 and states the observation count and zero replacement (printed page 18); Appendix I, Figure 18 is on PDF page 31. The queue claim and tolerance were not edited. The queue commit is `88c2049686b6449538b9dd99763b1644a7045bf5`.

The source PDF is retained at `evidence/paper.pdf` (SHA-256 `a92ebd09507a92d3022785dd4f9f3bfd3259505c35d11374206868eea485f6a1`), with a rendered page at `evidence/figure18.png`. The row transcription is `impl/israel_paid_amounts.csv`; its 18 row lengths sum to 171.

## Original artifact and implementation

No executable archive was identified. The paper states the R and WinBUGS algorithms were available upon request; see `evidence/original-attempt.log` and the registered queue entry. The paper's printed data and deterministic median calculation are sufficient, so the method was reimplemented as `impl/median.py`. This result checks the printed summary from the printed input, not the paper's MCMC algorithms.

## Reproduction command and evidence

Exact command: `bash reports/dong2014-israel-loss-median/recipe.sh`. It stages the implementation and transcription into `/work` and runs the calculation through `tools/sandbox.sh`. Two clean recipe invocations both print `VALUE israel_paid_claim_median 3871`; logs are `evidence/recipe-run.log` and `evidence/recipe-repeat.log`. Runtime and sandbox pins are recorded in `evidence/source-and-environment.md`.

G1 is pass (`not-possible`: no executable archive was identified); G2 is pass (the input and zero replacement were checked against Figure 18 and Section 5); G3 is pass (two recipe runs agree); G5 is not applicable to this reproduced deterministic result until its scheduled clean replay; G6 is pass.
