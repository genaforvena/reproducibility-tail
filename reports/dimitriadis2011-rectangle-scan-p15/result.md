# Dimitriadis (2011): rectangle scan probability, k=15

**Verdict: reproduced. Basis: reimplemented.** The independently written conditional multinomial dynamic program returned `0.99799604911293982`, within the registered absolute tolerance of `1e-7` from the paper's `0.9979961`.

## Claim and comparison

Section 6.1 and Table 3, n=500, d=365, equal cell probabilities, scan width 3, k=15: paper value `0.9979961`; registered tolerance `1e-7`; ours `0.99799604911293982`; absolute difference `5.0887061e-8`. The paper's Table 3 interval is approximately 0.9979960490927298–0.9979960491327331 and reports the nearest seven-decimal representation as 0.9979961. The frozen registration is `queue/dimitriadis2011-rectangle-scan-p15.json`, last touched by `2f7b4451e85c951079fae7a923e756a536bb1499`.

## Basis and method

The registered link is the paper and no executable author archive is provided, so the original implementation was `not-possible`; see `evidence/original-attempt.log`. The new implementation in `impl/rectangle_scan.cpp` follows the Markov recursion and multinomial transition in Sections 2 and 4, with inputs and approximation from Section 6.1. It tracks the number allocated and prior two cell counts, applying the k=15 bound to every consecutive triple. It uses standard double arithmetic rather than the paper's directed-rounding interval extension; the registered seven-decimal tolerance is much larger than the paper's interval width. Method extraction and source lines are in `evidence/paper-method-notes.md`.

## Exact recipe and environment

The exact command for both passes was:

```sh
SANDBOX_WALL_SECONDS=900 rtk bash reports/dimitriadis2011-rectangle-scan-p15/recipe.sh
```

The recipe passes the committed source on stdin to `tools/sandbox.sh`, compiles it with g++ 13.3.0 (`-std=c++17 -O2 -pipe`) and runs the resulting binary in `/work`, with the sandbox's read-only root and no network. Both passes exited 0 and printed the identical value. Logs: `evidence/attempt-1.log`, `evidence/attempt-2.log`. Environment pins and the produced binary hash are in `evidence/environment-pins.txt`. The recipe rebuilds from source in `impl/rectangle_scan.cpp`.
