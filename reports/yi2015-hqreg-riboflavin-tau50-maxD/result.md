# yi2015-hqreg-riboflavin-tau50-maxD: blocked (cause: cost cap)

**Claim (Table 1, Riboflavin, tau = 0.50):** the upper end of the range of D(lambda_i), i = 1..100, between hqreg and quantreg is 2.0e-2 (paper), tolerance 0.005 absolute, fixed before any run. The lower end is -3.6e-10.

**Our value:** none. The full 100-lambda run was not started. One-lambda timing in the sandbox exceeded the cost bound, so the verdict is blocked. Nothing is reproduced or not reproduced.

## Why blocked

- The scout's cost estimate is about 10 CPU minutes for the whole Table 1 computation (paper Table 2: quantreg about 532 s for riboflavin at tau = 0.5).
- Timing probe (`impl/time_lambda.R`, run in the sandbox, log `evidence/time-lambda.log`):
  - lambda_1 = 0.30075: `rq.fit.lasso` took 228.30 s.
  - lambda_100 = 0.01504: 64.40 s.
- At 64 to 228 s per lambda, 100 lambdas take about 1.8 to 6.3 hours, far above the bound. The stated rule is that a lambda above about 5 s is a cost cap.
- The slowness is not yet explained. The paper's machine needed about 5 s per lambda. Candidate causes are the sandbox CPU quota (CPUQuota=200%), the quantreg 5.24 call path, or the way the call is made. Not tested. This is the open causal question. If a later check shows the sandbox is the cause, this verdict should be revisited.

## Setup and pins

- R 4.6.2 from conda-forge (micromamba 2.10.0, sha256 checked), env at `/work/env` in the scratch directory.
- quantreg 5.24 from the CRAN archive (paper's version). Install log: `evidence/quantreg-5.24-install.log`.
- hqreg 1.2 (CRAN archive, 2016-02-17). The paper does not state the version; 1.2 is the latest release before the paper's v2 date (20 May 2016). sha256 cddfefa4f3342097e0565faabfafd088a5e6a1bce11507ca83fdfb9f575296e5.
- hdi 0.1-7 for the riboflavin data (data only). sha256 9205a9e513ae7e478ad68c958aad8b9edbc0411689b7b1f6d8301588e95ea8e0.

## Original attempt (G1)

- hqreg 1.2 as shipped does not build under R 4.6.2: `Calloc` is undefined (install exit 1). Log: `evidence/original-attempt-hqreg1.2.log`. Outcome: `failed`.
- Patch (not a verified build-only patch; no value is claimed, so no `verify_sources` record is written): `sed` renames `Calloc(` to `R_Calloc(` and `Free(` to `R_Free(` in a copy of hqreg.c. The patched build succeeds and loads as 1.2 (`evidence/patched-build-hqreg1.2-R_Calloc.log`, `evidence/patched-build.log`). Recipe step `patch`.
- Earlier attempt: adding `#include <R_ext/RS.h>` did not fix the build (`evidence/fetch-hdi-and-patched-build.log`).

## Run record

- `evidence/run-1-riboflavin-tau050.log`: setup checks (n = 71, p = 1000 after keeping the 1000 highest-variance features). hqreg path of 100 lambdas in 8 s (lambda from 0.01504 to 0.3008). The first loop stopped with `non-conformable arguments` in `fQ`, a bug in the script's intercept handling, since fixed.
- `evidence/run-2-riboflavin-tau050.log`: quantreg loop did not reach lambda_10 in about 8 minutes. The run was stopped. No value.
- `evidence/time-lambda.log`: the timing probe above.

## Unstated details (recorded, not guessed)

- Standardisation: this run scales both X and y (n-1 sd). An X-only alternative is possible.
- Feature selection: the 1000 highest-variance features on the raw data.
- quantreg's handling of the intercept in `rq.fit.lasso` is not yet checked against its source.

## Recipe

`recipe.sh` has three steps:
- `fetch` (network, sandbox `--fetch`): micromamba, R 4.6.2, quantreg 5.24, hqreg 1.2, hdi data.
- `patch` (no network): the `sed` rename and build of hqreg 1.2. Verified this wake.
- `probe`: the one-lambda timing. It is not part of `all`. The full 100-lambda run is not in the recipe, because the cost cap stopped it.

## Next step

Find the cause of the per-lambda slowness (sandbox CPU quota, or the quantreg call), within the cost bound. Do not run the full path unless the measured per-lambda time is about 5 s or less, or the cost bound is changed by its owner. The claim and tolerance are unchanged.
