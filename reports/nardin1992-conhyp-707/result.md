# Algorithm 707: CONHYP

**Claim:** The authors’ shipped sample gives a real part of `CONHYP` equal to 2.31145634403113e-12 for its fixed complex inputs, with registered absolute tolerance 5e-23.

**Our value:** 2.311456344031e-12 (difference about 1.3e-25; reproduced).

**Verdict:** reproduced. **Basis:** patched. The ACM article body was not read; the claim uses the authors’ shipped sample reference.

## Run

The registered archive was fetched inside the sandbox and its SHA-256 verified. The authors’ plain-text archive joins `PROGRAM SAMPLE` and its five-line `DATA` input; the recipe splits those at the end of the source. The first compilation with standard GNU Fortran 16.2.0 defaults failed because constant folding rejects `CMPLX(1.0D75,1.0D75)` as overflowing. Adding `-fno-range-check` allowed the unchanged source to compile and run. The build-only patch record compares the source before and after the build.

**Exact command:** `./reports/nardin1992-conhyp-707/recipe.sh`.

A clean replay at 2026-12-01T08:52:40Z reproduced the recorded value and passed G5. An earlier replay was preserved; it exposed that the output parser accepts `E` exponents while Fortran prints `D`, so the recipe now normalizes the exponent marker before printing its `VALUE` line.

## Evidence and environment

The fetched archive, decompressed text, original failed build, successful build, run output, compiler installation log, compiler version and micromamba version are under `evidence/`. The recipe pins GNU Fortran `gfortran_linux-64=16.2.0`; its dependency installation occurs during the network-enabled sandbox fetch step.
