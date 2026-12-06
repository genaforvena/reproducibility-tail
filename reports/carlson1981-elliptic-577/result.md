# carlson1981-elliptic-577: result

**Verdict: reproduced.** Basis: **patched** (workaround: the archive's single file cannot be built as one program, so verbatim line ranges are compiled as separate units; no line of the authors' source was edited).

## Claim

RJ(2,3,4,5) from ACM TOMS Algorithm 577 (Carlson and Notis, 1981), called with ERRTOL = 1.D-3 by the RJ test driver. The driver's comment gives the check value 0.14297 57966 71567 53833 23308. Registered as `paper` = 0.14297579667156753833 with `tol_abs` = 1.4297579667156755e-4 (ERRTOL times the value), fixed before the run.

## Result

- Paper (shipped check value): 0.14297579667156753833
- Ours: 0.1429757966715675 (driver output row for X,Y,Z,P = 2,3,4,5, column RJ, printed as `0.1429757966715675D+00`)
- Difference: about 4e-17, against a tolerance of 1.43e-4. Margin well under 1%.

## Original attempt (G1)

The archive is one Fortran file (`577.gz`, sha256 61ac0a82...). It holds four subroutines (RC, RF, RD, RJ) and six unnamed test drivers, each a main program. As shipped it cannot be compiled and linked as one program: `gfortran` reports `Error: Two main PROGRAMs`. Log: `evidence/original-attempt-build.log`. Outcome recorded as `failed`.

## What was run

1. Fetch (sandbox, network only here): `577.gz`, sha256 checked (`evidence/archive-sha256-check.txt`), gfortran 16 from conda-forge (`evidence/gfortran-version.txt`).
2. Unpack: the file copied verbatim to `tree/577.f`. Manifests `pre`, `mid`, `post` show no change to any file (`evidence/manifests/`).
3. Build (no edit): lines 27-128 (RC) and 392-536 (RJ) to one unit; lines 805-844 (RJ driver) to a second unit; lines 846-887 (42 input sets) to stdin. Compiled `gfortran -x f77 -O2 -std=legacy`. `tools/verify_sources.py record` classified the patch as `build-only` (exit 0). Log: `evidence/build.log`.
4. Run: `rj_driver < data_rj` inside the sandbox, exit 0. Output: `evidence/run-pass1.txt`.

## Environment pins

- GNU Fortran (conda-forge gcc 16.2.0-7) 16.2.0, flags `-O2 -std=legacy`.
- Sandbox: `tools/sandbox.sh` (read-only root, scratch on the spare drive, no network after fetch).

## Replay on 2026-12-04

The scheduled clean replay did not produce a value, so it does not challenge the recorded numeric match. The fetch log at `evidence/replay-2026-12-04T125123Z.log` records HTTP 500 from `https://micro.mamba.pm/api/micromamba/linux-64/latest`; the sandbox then had no `/work/bin/micromamba` or `/work/env16/bin/gfortran`, so compilation and execution failed and the recipe printed the empty line `VALUE rj_2345 `. The replay record remains `kind: clean`, `ok: false`, with an empty value map; G5 is fail and the ledger retains CHANGED. Do not replay this result again as part of this disposition.

The cause is that the fetch shell lacked fail-fast behavior: after micromamba download failed, the recipe continued through build and run steps and converted missing-toolchain errors into an empty value observation. The replay only establishes a fetch/toolchain failure on this date; it does not establish a change in the algorithm's output. The recipe now starts its fetch shell with `set -eu`, so a failed download, checksum, extraction, or environment creation stops setup before downstream commands run. The failed replay remains preserved in its separate log, and its tracked toolchain/output files are the prior successful evidence.

## Clean replay on 2026-12-06

After the recipe repair, `python3 tools/replay.py --repo . --id carlson1981-elliptic-577` completed from a clean scratch directory in 55 seconds. It emitted `rj_2345 = 0.1429757966715675`, agreeing with the recorded value; log: `evidence/replay-2026-12-06T084733Z.log`. This confirms that the 2026-12-04 CHANGED observation was a failed fetch/toolchain setup, not a numerical output change. The historical failed replay remains in `replayed`; the fresh clean result passes G5 and Carlson no longer appears on `checks/replay-due.py`.

## Gates and grade

G1 pass (original attempt logged). G2 pass (build-only; no paper check needed for the patch). G5 pass: the 2026-12-06 clean replay agrees with the recorded value; the failed 2026-12-04 replay remains preserved. Grade by the ledger rules: basis `patched`, verdict `reproduced`.

## Not established

- Single-run evidence. A second pass is required only for `not-reproduced`; this is reproduced, so none was made.
- Whether the authors' own build (any compiler) matches byte for byte: not tested; the claim is a numeric agreement to 17 digits.

Reproduce: `reports/carlson1981-elliptic-577/recipe.sh`.
