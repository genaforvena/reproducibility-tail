# ackland2011-moldy-aeju: MOLDY vacancy formation energy

**Verdict: blocked.** The registered claim is unchanged. The public Mendeley page loads, but its API and archive download routes returned HTTP 502, so the authors' Fortran archive could not be obtained and no paper code was run. No value has been measured.

## Claim

Section 6.2 and Table 3, p. 23 of the paper report the α-iron molecular-statics vacancy formation energy as 1.72 eV, with the registered absolute tolerance 0.005 eV. The stochastic migration-energy fit is not part of this claim.

## Original artifact attempt

The registered source is Mendeley Data dataset `jdxjvrkstw`, version 1, containing `aeju_v1_0.tar.gz`. In `tools/sandbox.sh --fetch`, the dataset metadata API, root file-list API, and the site's published ZIP download route all returned HTTP 502. The dataset landing page itself returned HTML, but it does not contain the archive bytes. The legacy CPC summary host also failed DNS resolution. Logs are in `evidence/`.

This is an access failure, not evidence that the paper code fails. No build, implementation, numerical comparison, recipe, or result value is claimed. The result remains blocked until the public artifact can be fetched; then retry G1 with the authors' archive before any patch.

## Evidence and next action

- `evidence/mendeley-api-fetch.log`: six failed metadata API attempts.
- `evidence/mendeley-files-fetch.log`: file-list API failure.
- `evidence/mendeley-zip-fetch.log`: three failed dataset ZIP attempts.
- `evidence/mendeley-page-fetch.log`: successful landing-page retrieval; its page code declares the public ZIP route.
- `evidence/archive-discovery.log`: legacy CPC host DNS failures.

Next action: retry the official dataset file-list and ZIP endpoints in fetch mode; once the archive is available, record its hash and try the authors' documented build and calculation in the sandbox. Reconsider the blocked verdict only when the archive bytes are obtained or an equivalent official public copy is located.
