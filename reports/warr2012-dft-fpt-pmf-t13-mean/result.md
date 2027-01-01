# warr2012-dft-fpt-pmf-t13-mean

**Verdict:** not-reproduced (cause: other, see below). Wording: *could not reproduce under these conditions*: the printed appendix code, run as printed in a sandboxed R 4.6.2 environment, returns a mean 3.95 below the paper's value, outside the registered tolerance.

**Basis:** `original` (the printed appendix code ran as printed, with no change to its computation; see "Extraction" below).

## Claim (registered 2027-01-01T13:17:10Z, frozen)

- Paper: Warr (2012), "Numerical Approximation of Probability Mass Functions Via the Inverse Discrete Fourier Transform", arXiv:1212.6546v1, Table 1 (page 11), row T13*, column Mean = 67.191.
- Claim metric: mean of the first-passage PMF returned by the appendix script, sum over x = 0..N-1 of x * T_1st_Pas_13[x], N = 2^17.
- Tolerance: tol_abs = 0.001 (fixed before the run).

## Values

| | value |
|---|---|
| paper (Table 1, T13*) | 67.191 |
| ours, appendix script as printed (pass 1) | 63.243624 |
| ours, appendix script as printed (pass 2, fresh env) | 63.243624 (identical to pass 1) |
| PMF sum (pass 1) | 1.0000000000 |
| minimum PMF entry (pass 1) | -8.79e-18 (round-off) |

Distance from the paper: 3.9476 (tol 0.001): mismatch.

## Diagnosis (cause)

The script's own outputs are internally consistent: the PMF sums to 1 and has no meaningful negative mass, so the script computes a valid distribution. Checking the inputs against the paper's Table 1 (diagnostic script, `impl/diagnostic-means.R`, `evidence/diagnostic-means.log`):

- T21 mean 2.076895 and variance 9.0765, T23 mean 2.729990 and variance 9.4618: both match Table 1 (2.0769, 9.0765, 2.7300, 9.4618). The discrete Weibull transcription and the DFT of T21 and T23 agree with the paper.
- T12 mean under the printed code (F12 built with p = 0.95): **1.052632**, but Table 1 gives T12 = 1.2500 and the text says T12 ~ geometric(0.8), whose mean is 1/0.8 = 1.25. The printed F12 = p e^{-iw} / (1 - (1-p) e^{-iw}) uses the SMP parameter p = 0.95 where the text's geometric(0.8) needs success probability 0.8.
- With T12 ~ geometric(0.8) substituted (same F21, F23, p = 0.95 elsewhere), the same FFT route gives mean T13 = **67.190992**, which matches the paper's 67.191 to rounding.

So the printed appendix code is internally inconsistent with the paper's stated model for T12, and the paper's value is consistent with the stated model. This is a diagnosis, not a verdict on the paper's value: the registered claim is the appendix script's output, and that output is 63.2436. We did not tune the script to the paper's value; the geometric(0.8) run is a diagnostic reported alongside the registered result, not a replacement for it.

## Extraction

The appendix is a printed listing in the arXiv v1 PDF, not a repository. The code was transcribed verbatim from the PDF text (`pdftotext -layout`, PDF sha256 afd40f2a113a2b0db85166d441849e51eb1821ca64573c2bf6be6985726895d5). Added to the transcription: only the CHECK and VALUE output lines (not part of the computation). Diagnostic lines live in a separate script.

## Passes

- Pass 1: `recipe.sh` from scratch (micromamba 2.10.0 sha256-checked, conda-forge r-base 4.6.2), value 63.243624. Logs: `evidence/pass1-*.log`, `evidence/pass1-values.txt`.
- Pass 2: full `recipe.sh` again from scratch, with a fresh micromamba and R environment re-fetched in the sandbox. Value 63.243624 (identical to pass 1). Logs: `evidence/pass2-*.log`.

The code has no random seed. The second pass therefore tests the environment (fresh fetch of R and its packages) and determinism, not a different seed. It does not test a different FFT implementation. A time-domain recursion was not run in this wake (time budget).

## Limits

- Only R 4.6.2 from conda-forge was tried. A different R or FFT backend could differ at round-off level, but a 3.95 gap is far above round-off (the PMF sums to 1 and the minimum is at round-off).
- The transcription is from the PDF text. A typesetting error in the listing itself would show up as a difference from the PDF, which we have not found; the geometric(0.8) diagnostic points to the p in F12, not a transcription artifact.
- The author's own archive was not available. The paper gives no repository (scout note: "no separate repository found").
- Contact with authors is a person's decision; any upstream note would be drafted in `upstream-draft.md` for human review first.

## Gates

G1 (original attempt first): the printed listing was run as printed; the attempt and its log are the pass-1 run. G2: basis `original`, no patch. G3: standard checks (`checks/gates.py`). G5 replay: not applicable in this wake.

## Recipe

`recipe.sh` rebuilds the fetch and run from scratch. The verdict is the value printed by `impl/warr2012.R`; the diagnostic is in `impl/diagnostic-means.R`, run separately through the sandbox.
