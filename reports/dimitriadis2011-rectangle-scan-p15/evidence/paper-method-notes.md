# Paper-method notes

Source: Dimitriadis, “Rigorous Computing of Rectangle Scan Probabilities for Markov Increments,” arXiv:1109.3254v1, https://arxiv.org/html/1109.3254v1.

- Section 2, Algorithm A (HTML lines 60–85), gives the dynamic recursion for Markov increments.
- Section 4, Example 4.1 (lines 120–132), says the multinomial cumulative sums form a Markov chain and gives the conditional binomial transition. For equal probabilities, after allocating `s` of `n` balls across `r` remaining cells, the next cell count is Binomial(`n-s`, `1/r`).
- Section 6.1 (lines 255–268) specifies `n=500`, `d=365`, equal cell probabilities, scan width 3, and reports the nearest seven-decimal approximation for k=15 as `0.9979961` with absolute error below `1e-7`.
- Table 3 (lines 292–293, 328) lists the k=15 interval endpoints as hex-float values and the same approximation. The implementation uses the paper's exact-event probability, not the upper-tail complement.
- Section 6.2.2 (lines 465–475) provides runtime comparisons for nearby parameter cases; scout's 45 CPU-minute estimate remains the registered cost bound for this entry.

Implementation mapping: the state stores the allocated count total and the preceding two daily counts; transitions apply the conditional binomial probability; each third-or-later count is retained only when the three-count sum is at most 15. The implementation is new code and uses ordinary IEEE double arithmetic, not the paper's directed-rounding interval extension. The pre-registered tolerance (1e-7) is the paper's stated nearest-seven-decimal error bound.
