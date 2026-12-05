# FDLIBM 5.3 README Example 2

## Claim and verdict

The registered claim is the shipped README, Section 4 Example 2, output for `y0(1e300)` in `_IEEE_` mode: `-1.36813604503424810557e-151`. The reproduced binary64 value is `-1.36813604503424810557e-151`; the registered absolute tolerance is `1e-166`. Verdict: **reproduced**. Basis: **patched** (build-only compiler flags). This is an artifact-reference result, not a value taken from a paper.

## Run and environment

Exact command: `bash reports/fdlibm2002-y0-large-argument-ieee/recipe.sh`. It downloads the registered public archive, checks SHA-256 `9e2c9c1601039d55da2ae0c5d9d2b5d88a3bc877e6ac9bff781c1f60c4faec99`, compiles in `tools/sandbox.sh`, and runs the example twice in fresh directories. The recipe output is in `evidence/recipe-run.log`; the individual values are in `evidence/pass1.log` and `evidence/pass2.log`.

Environment: sandbox compiler `cc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0`; sandbox configuration is defined in `tools/sandbox.sh` (3 GiB memory, 200% CPU, 3600 second wall cap, no network except the fetch step). Build commands and compiler flags are recorded in `result.json` and the recipe.

## Original attempt and build-only evidence

The first, unpatched README build/example attempt is retained at `evidence/original-attempt-g1.log`. GCC folded the example call to its own builtin instead of linking FDLIBM's `y0`; separate diagnostics are retained at `evidence/nobuiltin-diagnostic.log` and `evidence/little-endian-diagnostic.log`. The patched build supplies the README's `__LITTLE_ENDIAN` define and disables only GCC's `y0` builtin for the example driver.

The prior wake's incomplete attempt is preserved in the `attempt-886-*` evidence files. It failed when the sandbox compiler was given the host scratch path `/mnt/mishe-scratch/.../example2.c`, which is not visible inside the sandbox. That attempt stopped before `manifest.post`, `verify_sources.py record`, and patched output runs. The recipe now uses the mounted sandbox path `/work/example2.c`.

The repaired recipe's manifests compare 85 author source/build files and report zero files changed by the rerun before or during the build. `verify_sources.py record` classifies this as `build-only`; see `result.json` and `evidence/manifest.pre`, `manifest.mid`, and `manifest.post`. Two fresh patched-library runs agree exactly and match the registered value. G3 is pass. G5 is pending a scheduled clean replay; G6 is not applicable.
