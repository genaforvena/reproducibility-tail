# Daniluk (2014): RHEED Figure 7 reference curve

**Verdict: reproduced.** The authors' unmodified C++ program generated the registered first intensity exactly, and all 500 computed intensities match the shipped curve numerically.

## Claim

The registered claim is the specular intensity at glancing angle `0.5` from curve 1 of the shipped Figure 7 reference, `0.146495`, with absolute tolerance `1e-6`. The queue entry and tolerance were not changed. The copied reference is `evidence/Fig7-curve-1.dat` (SHA-256 `6198774b1c96eab8036e45b6e87508aeb2b1969552985228559754a2be1df7b2`); its source archive SHA-256 is `b1f459d5152aad4a6977a06dd8d1518ec0763ee5dfc4ef345dc322dabe8ba3f2`.

## Original artifact attempt

The archive was fetched from the registered Mendeley public URL and its SHA-256 matched the queue. In the sandbox, the unmodified `RHEED_DIFF.cpp` was compiled using its documented command, `g++ RHEED_DIFF.cpp -o RHEED_DIFF`, then run with a newline on stdin to satisfy its final `cin.get()`. Toolchain: g++ (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0. The calculation completed. Both the reference and generated curve have 500 rows; all parsed angle and intensity values match, with maximum absolute intensity difference `0`. The registered first value is `0.146495`.

The generated text file's SHA-256 differs from the reference because the byte formatting differs; numeric rows match exactly. Evidence and full environment/command details are in `evidence/original-attempt.log`. `recipe.sh` fetches and hash-checks the public archive, rebuilds and runs in `tools/sandbox.sh`, compares two clean calculations against all reference rows, and prints the registered `VALUE` line.
