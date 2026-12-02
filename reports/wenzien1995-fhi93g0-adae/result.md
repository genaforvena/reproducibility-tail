# Wenzien et al. (1995), fhi93g0: result

**Verdict: blocked.** No numerical result was produced. The CPC source fetch again failed because `cpc.cs.qub.ac.uk` did not resolve. Inspection of the paper's printed test input shows that the Na and Al radial-potential tables omit intermediate rows with ellipses (printed page 245 / PDF page 16). Those samples are required to construct the potentials for the layer-KKR calculation; the paper does not provide them elsewhere in the test input. Reimplementing without those physical inputs would require guessing them. The output value is not used to infer or tune the missing samples.

## Registered claim

Section 6 test run, printed page 248 (PDF page 19): total k-resolved local density of states for layer index 1, sublayer 1, energy 8.8 eV and the Gamma point: **0.069920**, with registered absolute tolerance **0.00001**. The claim and tolerance are unchanged from `queue/wenzien1995-fhi93g0-adae.json`.

## Original artifact attempt

The exact command was:

```sh
tools/sandbox.sh --fetch wenzien1995-fhi93g0-adae -- bash -lc 'curl -L --connect-timeout 15 --max-time 45 -sS -o /work/ADAE.html -w "HTTP=%{http_code} bytes=%{size_download} final=%{url_effective}\\n" https://cpc.cs.qub.ac.uk/summaries/ADAE.html'
```

It ran in the network-enabled fetch phase of `tools/sandbox.sh`; curl 8.5.0 reported `Could not resolve host: cpc.cs.qub.ac.uk`, HTTP 000, zero bytes, exit 6. The original source was not run. This is recorded as `failed`, not `not-possible`: the paper says the source archive exists, but this fetch did not retrieve it. Full output is in `evidence/original-attempt.txt`.

## Why a paper-based implementation is blocked

The test input is not a complete numerical specification. On printed page 245, the Na and Al potential tables show initial rows, an explicit `...` omission, and a final row. Their radial-potential samples are needed by the solver, and the PDF supplies no values for the omitted rows. The reported LDOS cannot legitimately fill that gap. The precise evidence and inspection procedure are in `evidence/input-gap.txt`. A hash-verifiable copy of the authors' archive, or a complete published copy of these potential samples, would change this disposition.

## Pins and evidence

- Queue commit: `a7994988170dc40177a55d72c0c3576c1c85d83e`.
- Public paper PDF fetched from the URL registered in the queue, HTTP 200, 954,871 bytes; SHA256 `1c70a52c7c9e532983964bea6bc5d7ac07e722dca0d9c7003ed82110acc7733a`, kept at `evidence/paper.pdf`.
- Original source fetch and exact error: `evidence/original-attempt.txt`; scheduled retry command and output: `evidence/retry-attempt.txt`.
- Missing numerical input evidence: `evidence/input-gap.txt`.
- Re-runnable source availability check: `recipe.sh`; it does not run code or produce a claim value while the archive remains unavailable.
- No value is recorded (`ours: null`); gates are not applicable until a runnable artifact or checked implementation exists.

## Next step

When the CPC endpoint or another verifiable public copy of the authors' archive becomes reachable, fetch and hash it, then rebuild and run the authors' Fortran first under `tools/sandbox.sh`. A complete published copy of the omitted potential samples would also permit a faithful paper-based implementation.
