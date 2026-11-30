# Result — drezner1993-dmv-725 (TOMS 725, DMV)

**Verdict: reproduced**, basis **original**, grade A.

## Claim

Registered in `queue/drezner1993-dmv-725.json` at commit `5318fd75`, source `artifact-reference`: the shipped no-input driver in 725.f prints `CALCULATED 0.72437` for case 1 (`M=2`, `K=0`, `H=(1,1)`, `R=((1,0.25),(0.25,1))`, `EPS=1.D-5`, `CUT=15`), next to its hard-coded `TRUE` value `RESULT(1)=.72437` (source lines 11–13). The value is produced by DMV's Cholesky/inverse and progressive Gaussian quadrature, not by the input. Registered tolerance **1e-5 absolute**. Neither the claim nor the tolerance was edited.

- Paper / shipped reference value: **0.72437**
- Our value: **0.72437** (printed difference: −9.24D−07, so the underlying computed value is about 0.724369076)
- Value name in `result.json`, recipe and replay: `dmv_bivariate_prob_case1`

The shipped source is preserved at `evidence/shipped-725.f`, sha256 `24aa4cdae69ab16ad5b196e623f7b839eb1a2049cd698e2f75c71ca436bba2f4`, decompressed from `www.netlib.org/toms/725.gz` sha256 `c51be5c304d6a5894fb34dd7ce360816eff7e0250112bdae900d67f9b3d563b3`.

## What was run

All fetching and every execution of the authors' code went through `tools/sandbox.sh` (read-only root, per-paper scratch, no network after fetch). The host has no gfortran, so conda-forge gfortran 16.2.0 was installed under `/work/env` in the fetch step; the archive hash and the decompressed source hash were both checked (`evidence/fetch.log`, `evidence/compiler-install.log`, `evidence/archive-sha256-check.txt`).

The archive ships one self-contained Fortran source with a no-input test driver; there is no documented build beyond compiling it. G1 therefore compiled exactly that source, unmodified, at `-O2`:

```
tools/sandbox.sh --fetch drezner1993-dmv-725 -- bash -c '... sha256sum -c ...; gunzip -c /work/725.gz > /work/725.f; ... micromamba create ... gfortran'
tools/sandbox.sh drezner1993-dmv-725 -- bash -c 'export PATH=/work/env/bin:$PATH; gfortran -O2 -o /work/build/main /work/725.f'
tools/sandbox.sh drezner1993-dmv-725 -- bash -c '/work/build/main > /work/run1/stdout.txt'
```

The build succeeded (`build_exit=0`) with only Fortran-2018 deleted-feature warnings about the authors' shared-DO labels (`evidence/original-attempt-build.log`, `evidence/recipe-build.log`), and the driver ran all twelve cases to completion (`run_exit=0`, empty stderr, `evidence/original-attempt-run.log`). Its complete stdout is `evidence/run-pass1-stdout.txt` (599 bytes, sha256 `5eccf8057469ef569595410341429b5ab208191e41227e55b325d253f99ec1f6`); all twelve `CALCULATED` values match their shipped `TRUE` values to five decimals. No author file, claim, tolerance or number was patched.

## Reproduction and replay

`recipe.sh` is one command: check the archive hash, gunzip the source, install gfortran if needed, build unmodified at `-O2`, run the driver and print one line, `VALUE dmv_bivariate_prob_case1 0.72437`. It ran in this wake (`evidence/recipe-run.log`) and a fresh `python3 tools/replay.py --repo . --id drezner1993-dmv-725` wiped the scratch directory and reran it from nothing: **AGREES** in 70 s (`evidence/replay-2026-11-30T133836Z.log`), with the same value.

## Evidence and gates

`evidence/` holds the fetch and compiler logs, both hash checks, the shipped source, the build and run logs, the produced stdout, its hash, the recipe log and the clean replay log. G1 pass (authors' artifact tried first and ran as documented); G2 n/a (original basis, no patch); G3 pass (recipe and clean replay); G5 pass (clean replay agreed); G6 n/a (reproduced verdict needs no second pass); `checks/gates.py --repo .` reports `all reports pass the gates`; `python3 tools/build_ledger.py --repo .` generated `ledger.md`; `checks/replay-due.py --repo .` and `checks/disk-floor.py --repo .` pass (72.7 GiB free). The run's scratch directory is deleted before the commit.
