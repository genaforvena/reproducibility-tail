# Source and environment

- Paper: Dong, Chan and Peters (2014), arXiv:1402.2492v1, `paper.pdf`, SHA-256 `a92ebd09507a92d3022785dd4f9f3bfd3259505c35d11374206868eea485f6a1`.
- Source location: Section 5, printed page 18 says the data in Figure 18 contain 171 observations and that two zero claims were replaced with 0.01; Appendix I, Figure 18 is on PDF page 31. See `figure18.png` and the full retained PDF.
- The figure has rows of 18 through 1 cells (sum 171). The transcription in `../impl/israel_paid_amounts.csv` follows accident-quarter rows from top to bottom and development-quarter columns left to right. The two displayed 0.01 values are retained as printed.
- Exact recipe command: `bash reports/dong2014-israel-loss-median/recipe.sh`.
- The recipe stages `impl/median.py` and `impl/israel_paid_amounts.csv` into the per-paper sandbox scratch directory, then runs `python3 /work/median.py /work/israel_paid_amounts.csv` through `tools/sandbox.sh`.
- Runtime: Python 3.12.3, standard library only. No randomness or external dependencies. Sandbox defaults: 3 GiB memory, 200% CPU, 3600 second runtime, read-only root, no network during calculation.
- Both retained recipe runs print `VALUE israel_paid_claim_median 3871`; see `recipe-run.log` and `recipe-repeat.log`.
