# Wenzien et al. (1995), fhi93g0: result

**Verdict: blocked.** No numerical result was produced. The CPC Program Library hostname in the registered entry did not resolve during the original artifact fetch (`curl` exit 6). The paper supplies a 4,288 Kbyte Fortran archive citation and a complete named test input/output, so missing code by itself is not treated as a reason to block. The remaining route is a full layer-KKR surface Green-function implementation and independent validation. The paper describes the physical setup and high-level method, but the implementation depends on the referenced pseudopotential and prior method work; reproducing and checking that solver is beyond the method's fixed one-wake implementation allowance.

## Registered claim

Section 6 test run, printed page 248 (PDF page 19): total k-resolved local density of states for layer index 1, sublayer 1, energy 8.8 eV and the Gamma point: **0.069920**, with registered absolute tolerance **0.00001**. The claim and tolerance are unchanged from `queue/wenzien1995-fhi93g0-adae.json`.

## Original artifact attempt

The exact command was:

```sh
tools/sandbox.sh --fetch wenzien1995-fhi93g0-adae -- bash -lc 'curl -L --connect-timeout 15 --max-time 45 -sS -o /work/ADAE.html -w "HTTP=%{http_code} bytes=%{size_download} final=%{url_effective}\\n" https://cpc.cs.qub.ac.uk/summaries/ADAE.html'
```

It ran in the network-enabled fetch phase of `tools/sandbox.sh`; curl 8.5.0 reported `Could not resolve host: cpc.cs.qub.ac.uk`, HTTP 000, zero bytes, exit 6. The original source was not run. This is recorded as `failed`, not `not-possible`: the paper says the source archive exists, but this fetch did not retrieve it. Full output is in `evidence/original-attempt.txt`.

## Why implementation is deferred

The article's test input is printed on pages 245–246 and its claimed result on page 248. Its method is a layer KKR surface Green-function solver; the article also points to separate prior work for the pseudopotential radial functions and related calculations. Completing a faithful solver plus a cross-check is larger than the fixed one-wake implementation allowance. No input, seed, tolerance, or parameter was guessed or tuned, and no partial implementation is being represented as a result.

## Pins and evidence

- Queue commit: `a7994988170dc40177a55d72c0c3576c1c85d83e`.
- Public paper PDF fetched from the URL registered in the queue, HTTP 200, 954,871 bytes; SHA256 `1c70a52c7c9e532983964bea6bc5d7ac07e722dca0d9c7003ed82110acc7733a`, kept at `evidence/paper.pdf`.
- Original source fetch and exact error: `evidence/original-attempt.txt`.
- Re-runnable source availability check: `recipe.sh`; it does not run code or produce a claim value while the archive remains unavailable.
- No value is recorded (`ours: null`); gates are not applicable until a runnable artifact or checked implementation exists.

## Next step

When the CPC endpoint or another verifiable public copy of the authors' archive becomes reachable, fetch and hash it, then rebuild and run the authors' Fortran first under `tools/sandbox.sh`. If the archive remains unavailable, continue the paper-based implementation in a later bounded wake, preserving the original attempt and cross-checking the implementation before judging the registered value.
