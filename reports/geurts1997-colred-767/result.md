# geurts1997-colred-767: result

**Verdict: reproduced.** Basis: `patched` (build-only; no authors' source file changed).
The run and its record are from 2026-11-27; this narrative was added on 2026-11-30
because the report had a `result.json` and a clean replay but no `result.md`, which
left the entry open in `checks/queue-state.py`. The record, claim and tolerance were
not changed.

## Claim (registered before any run, queue/geurts1997-colred-767.json)

The registered claim is the `R(0)` row 1 column 1 entry of the column reduced
polynomial matrix `R(s) = P(s) U(s)` for COLRED example 2 (degree `DP=3`,
`MP=NP=2`, tolerance `0.100D-09`) in the archive's own shipped driver output
`Drivers/Dp/RES`: **151.9532407**, with registered absolute tolerance `5e-8`.
The tolerance is half a unit in the last printed decimal. This is an artifact
match against the authors' shipped reference, not a value read from the ACM
article; the article was not available in the sandbox.

## Our value

| | `R(0)(1,1)`, COLRED example 2 |
|---|---|
| shipped `Drivers/Dp/RES` | 151.9532407 |
| rerun, original data file on stdin | 151.9532407 |
| clean replay from wiped scratch, 2026-11-27T13:29:30Z | 151.9532407 |

Difference 0.0 against tolerance `5e-8` (0% of the tolerance). The value is the
first entry of the `R( 0)` block under `COLRED TEST DRIVER RESULTS, EXAMPLE( 2)`
in `evidence/run-pass1.out`. The whole 826-line run output matches the shipped
`RES` line for line after normalising the sign of zero: this compiler prints
`-0.0000000` where the shipped file prints `0.0000000`. The normalised diff is
empty (`evidence/compare-signed-zero-normalised.txt`, 0 lines). Only values at
the driver's printed precision (seven decimals) are available; the full-precision
coefficient is not printed.

## Exact command

    bash reports/geurts1997-colred-767/recipe.sh

The recipe fetches the archive and installs the compiler inside the sandbox,
unpacks the shell archive, takes the original-attempt and build manifests,
compiles the unedited Fortran sources with the authors' driver, runs it on the
archive's `Drivers/Dp/data`, records the build-only proof, and prints the value
as `VALUE R(0)(1,1), COLRED example 2 151.9532407`. Every execution of the
authors' code goes through `tools/sandbox.sh`; the binary and output live only
in the paper's scratch directory.

Build command, exactly as recorded in `result.json`:

    mkdir -p /work/build && cd /work/build && export PATH=/work/env16/bin:$PATH && T=/work/tree && gfortran -O2 -std=legacy $T/Drivers/Dp/driver.f $T/Src/Dp/src.f $T/Src/Dp/blas1.f $T/Src/Dp/blas2.f $T/Src/Dp/lapack.f -o colred; echo "gfortran exit=$?"

## Environment pins

- Archive: `https://netlib.org/toms/767.gz`, sha256
  `240d6fbc7a8a48902aa545c914356479492fbd8840222bbf2a376a5b5953a3f8`, matching
  `queue/geurts1997-colred-767.json`. The recipe rechecks the hash each run
  (`evidence/archive-sha256-check.txt`).
- Shipped reference: `Drivers/Dp/RES` from that archive, sha256
  `16668a76d66c6b23d29fe1a08295c75712fbffd88997a89b99fe66aa6f6904b6`
  (copy at `evidence/shipped-res.txt`).
- Compiler: GNU Fortran (conda-forge gcc 16.2.0-7) 16.2.0, installed by
  micromamba in the sandbox during the fetch step; flags `-O2 -std=legacy`.
- Execution: `tools/sandbox.sh` with read-only root, no network after fetch,
  per-paper scratch on the spare drive. Queue commit the run was made against:
  `4d3e1b3c5a6200ecff738bde9b7c0b909932745d`.

## Gates

- G1 (original attempt first): the shipped tree has no Makefile or build script;
  `make` in `Drivers/Dp` printed `make: *** No targets specified and no makefile
  found. Stop.` (exit 2), logged in `evidence/original-attempt-build.log`.
  Outcome `failed`, so basis `patched` is correct.
- G2: not needed. The patch is build-only and proved from bytes: pre, mid and
  post manifests each compare 5 authors' files with zero modified, removed or
  added files; `verify_sources.py record` exited 0 with `patch kind build-only`.
- G3: the value printed by the run agrees with the shipped reference, and a
  clean replay from wiped scratch printed the same value with the same
  normalised whole-output comparison (0 differing lines).
- G5: `tools/replay.py --repo . --id geurts1997-colred-767` at
  2026-11-27T13:29:30Z wiped scratch, rebuilt from nothing and reported
  `AGREES: agrees with the record` in 65 s. Log:
  `evidence/replay-2026-11-27T132930Z.log`. No replayed entry was edited by hand.
- G6: not applicable; the verdict is a reproduction, not a `not-reproduced`
  claim, and no contact with the authors was made or drafted.

## Evidence

All paths are under `reports/geurts1997-colred-767/evidence/`:

- `recipe-run.log`, `replay-2026-11-27T132930Z.log` — full run and replay logs;
- `original-attempt-build.log`, `build-run.log` — the failed original `make`
  and the successful build/run;
- `run-pass1.out`, `run-pass1.err`, `shipped-res.txt`, `shipped-res.sha256`,
  `shipped-res.norm`, `run-pass1.norm`, `compare-signed-zero-normalised.txt`;
- `archive-sha256-check.txt`, `gfortran-version.txt`;
- `manifest.pre`, `manifest.mid`, `manifest.post` and their copies in
  `manifests/` — the build-only proof.

## Limits

- The claim is one printed coefficient. The other ten example outputs, the
  unimodular transform and residuals were not assigned registered tolerances,
  although the whole printed run was compared with the shipped file.
- The shipped reference is the authors' own output: this shows the old code
  still computes what its authors saw, not that a number printed in the ACM
  article was independently checked.
- There was no authors' build command to run; compiling their unedited sources
  with the registered driver is a build-only workaround, not a documented
  `make` path. The arithmetic is theirs, the compiler and flags are not.
- No stochastic quantity or unstated seed is involved, so the second-pass rule
  for `not-reproduced` verdicts does not apply; the clean replay covers the
  repeatability check instead.
