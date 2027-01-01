# breinholt1998-hilbert-781: reproduced (basis: patched, build-only)

**Paper.** Breinholt, Schierz & Krueger, "Generating Hilbert's Space-Filling Curves by Recursion", ACM TOMS 24(2), 1998, Algorithm 781. The paper was not read (paywalled); the claim rests on the Netlib archive's shipped transcript.

**Claim (registered, frozen).** Running the archive's `src.c` on its shipped input (width 16, resolution 1, then -1) reproduces the shipped `Src/C/Sp/Res` transcript: 256 coordinate pairs, sum of x 1920, sum of y 1920, point 128 = (7,8), point 129 = (8,8). Tolerance 0 (integers).

**Our values.** All seven match exactly (256, 1920, 1920, 7, 8, 8, 8). The program's output is byte-identical to `Res` (`evidence/res-compare.txt`) and identical across two runs (`evidence/pass1-stdout.txt`, `pass2-stdout.txt`).

**Basis: patched (build-only).** The authors' `src.c` does not link with gcc because `log10` is undefined; the original attempt failed at link (`evidence/original-attempt.log`). The only change is the link flag `-lm`. The source manifests before, at mid and after the build are identical (`evidence/manifest.*`; `result.json` `patch.kind = build-only`), so no G2 paper check is needed.

**Command.** `reports/breinholt1998-hilbert-781/recipe.sh` (fetch with sha256 check, extract the shar members as text with `impl/extract_shar.py`, build `gcc -O0 -o hilbert src.c -lm`, run in `tools/sandbox.sh`).

**Pins.** gcc 13.3.0 (Ubuntu 24.04 host, inside the sandbox via `/usr`). Archive `781.gz` sha256 `169bd8ff...`, matches the queue entry. Shipped `Res` sha256 `44b15bfa...`, matches.

**Caveats.** The registered reference file is a member of the archive, so this checks the transcript the authors shipped, not the printed paper. The shar members were extracted as text, never executed.

**Grade.** B (authors' code, build fix only).
