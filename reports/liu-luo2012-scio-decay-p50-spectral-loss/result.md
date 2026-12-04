# Liu and Luo (2012): SCIO decay model, p=50

**Verdict: blocked.** No value was produced because a required part of the published simulation method is unstated.

## Claim

The unchanged registration is the Section 5.2, Table 1 Spectral Norm value for SCIO under the decay model at p=50: 10.0, absolute tolerance 0.3. The scout registered seed 1 before this rerun. Queue commit: `85dfbc10fd3fb32c7ce46a514b42bb8a2ab8a524`.

## Original artifact attempt

The registered CRAN archive `scio_0.6.1.tar.gz` was fetched through the fetch-enabled sandbox. Its SHA-256 is `c5789031af69cac67a1d463c6cd224c495888a050082933d3e72ccb399d62540`. The package source was installed with R 4.4.3 and GNU Fortran 16.2.0 in the sandbox. The install logs preserve the initial missing-R attempt, the first Fortran PATH failure, and the successful package installation. Environment pins are in `evidence/environment-pins.log`.

The package includes the SCIO estimator but no Table 1 simulation driver. Section 5.2 says each replication compares 50 tuning parameters and selects the one with minimum validation Bregman loss. It does not give the lambda values, endpoints, spacing, or a rule to generate them. The archived `scio()` function requires an explicit `lambda` and defines no default path. A chosen path can change which estimator wins validation and the reported loss, so supplying one would guess a method parameter. The evidence and exact gap are in `evidence/paper-method-gap.txt`.

## Disposition

The claim remains blocked pending a published supplement or author-distributed driver that establishes the 50-value lambda grid. `note-to-scout.md` records the specification gap. No claim value or recipe is reported, and no numeric outcome is inferred.
