# gaviano2003-gkls-829 — reproduced

## Claim

The shipped `C/Dp/Drivers/test001.txt` reference gives the global minimizer of D-type function 1, dimension 2, as `(-0.136, 0.824)` (function value `-1`, local minimizer 2). The registered absolute tolerance is `0.001` for each coordinate. This is an artifact-reference claim; the paper's tables were not used.

## Result

The authors' generator produced x1 `-0.136` and x2 `0.824`, matching both registered values. Its complete `test001.txt` output matched the archive's shipped reference (apart from the final newline). Verdict: **reproduced**. Basis: **patched**, build-only.

The original documented `make CC=gcc` attempt failed at link time because the host's default `--as-needed` handling dropped `libm`; the log is preserved at `evidence/original-attempt.log`. The authors' Makefile then built with `make CC=gcc CFLAGS=-Wl,--no-as-needed`. The pre, mid and post source manifests show no source changes; `verify_sources.py record` classified this as build-only. The archive SHA-256 matched the registered queue entry.

## Reproduction and replay

Recipe: `./reports/gaviano2003-gkls-829/recipe.sh`. It fetches Netlib TOMS 829 (`e4bd1b05f73b9a697c69998ba190226b38133b68d83f0b3da2cd8d9f99a5f5f6`), builds and runs the authors' C code inside `tools/sandbox.sh`. The recipe's two clean runs and generated outputs are preserved in `evidence/run1-test001.txt`, `evidence/run2-test001.txt`, and `evidence/recipe-run.log`. The sandbox build log is `evidence/build.log`; the build-only manifests are in `evidence/manifest.{pre,mid,post}`. The original failed attempt is retained as above.

G5 clean replay command: `python3 tools/replay.py --repo . --id gaviano2003-gkls-829`. On 2026-12-03T20:07:12Z it reported `AGREES`; both values matched the record. Replay log: `evidence/replay-2026-12-03T200712Z.log`. The earlier clean replay on 2026-11-26 also agreed. The generated `result.json` contains both records.

Queue claim commit: `476ff036e6653bbe34441fc99882fbe7e1c4280e`.
