# Manzhos and Loock (2003): Glass Onion image correction

**Verdict: blocked.** No ellipticity value was produced. The registered claim remains unchanged: `ep = 1.05`, absolute tolerance `0.01`.

## Evidence and limitation

The paper PDF was fetched from the public CiteSeerX copy for inspection (187,893 bytes, SHA-256 `5dd6024ba5ecd1e8f1c4b81ac63971cd97dbd01788288e04197508802b7b8a37`). On p. 84, the authors state that the vertical axis of the experimental photoelectron image shown in Fig. 2 was reduced by about 5%, `ep = 1.05`. This confirms the registered paper value.

The original CPC ADRY fetch was attempted inside `tools/sandbox.sh --fetch`; curl exited 6 because `cpc.cs.qub.ac.uk` did not resolve. No original code or test data was obtained, and no paper code was run. The PDF's Fig. 2 is a printed multi-panel comparison, not the original image's pixel array. The fit also needs a velocity profile and its Fourier-spectrum objective; the text does not give the raw input pixels, initial center coordinates, or enough implementation details to reproduce the authors' fit from that printed rendering. Extracting pixels from the illustration or inferring settings to force the reported result would not test the registered method.

The paper confirms that the image correction maximizes high-frequency content in the velocity profile's Fourier spectrum over center coordinates and ellipticity, with convergence limits for center and `ep` (pp. 83–84). It does not publish the exact image bytes or the implementation state needed to regenerate the authors' result. Recovery requests and hashes are in `evidence/source-recovery.log`.

## Claim

- Paper value: **1.05**.
- Our value: **unknown**.
- Tolerance: **0.01**, unchanged from the queue registration.
- Queue commit: `ad1f853ecc33b1e71f39701460bdf045fbbf0a19`.
- Basis: not applicable; the original artifact could not be obtained.

## What would unblock this

The exact experimental photoelectron image used for Fig. 3, plus the original ADRY archive or a sufficiently complete description of its geometry-fit and velocity-profile calculation. If those bytes become publicly available, run the authors' unchanged code first through `tools/sandbox.sh`.
