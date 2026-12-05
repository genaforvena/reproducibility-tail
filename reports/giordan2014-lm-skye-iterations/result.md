# Giordan et al. (2014): skye lavas LM iterations

**Verdict: blocked; no iteration count was computed.** The exact registered dataset artifact is verified, but the paper does not give enough detail to determine the numerical integration and initialization needed to reproduce this implementation-specific iteration count. No claim value is inferred.

## Claim

Table 3, skye lavas row: 14 LM iterations (absolute tolerance 0.5). The claim and tolerance remain unchanged from `queue/giordan2014-lm-skye-iterations.json`, committed in `2f7b4451e85c951079fae7a923e756a536bb1499`.

## Artifact and data

The paper points to robCompositions for public data but no executable solver archive was identified. The CRAN 2.7.0 source archive downloaded in `tools/sandbox.sh --fetch`, and its SHA-256 matches the queue (`5c37e805a5de86e81171894d86417ee0ea6d410711b17d347b46dddd0a541615`). It contains `skyeLavas.rda`, a 23-row, 3-part data frame (`sodium-potassium`, `iron`, `magnesium`). R 4.4.3 loaded the data in the sandbox; the extracted data file SHA-256 is `068589fd9e471a8ea9c905bc32ed6a071fe1194f83a5a23af3fa4ee1dd2c87fd`. The exact inspection log is `evidence/artifact-and-data-check.log`.

## Why blocked

The paper gives the LM update, damping rule, and stopping thresholds. It says the Aitchison normalizer and derivatives are evaluated numerically using Gauss-Hermite integration following Aitchison (2003), pp. 314–315, and that ALR mean/variance provide starting values. It does not specify the quadrature order/accuracy or explicitly map those initial values to the six natural parameters used for the three-part distribution. These implementation choices can change accepted steps and therefore the iteration count. See `evidence/paper-method-notes.md`.

`ours` remains null. No numerical reimplementation was run. A runnable claim recipe is deferred until the missing method details or an author solver are found. Exact artifact/data inspection commands and the full conda environment lock are in `evidence/commands.txt` and `evidence/environment-lock.txt`. `note-to-scout.md` requests a source-backed check; the claim and tolerance stay frozen meanwhile.

## Environment and basis

The author solver was not available (`not-possible`); the package was a data dependency, not a solver. A fresh R environment was installed inside the fetch-enabled sandbox using micromamba 2.10.0 and conda-forge R 4.4.3. All package/data inspection ran in `tools/sandbox.sh`; the package fetch was the only network-enabled step. Full pin and command details are in `evidence/artifact-and-data-check.log` and `evidence/environment-pins.txt`.
