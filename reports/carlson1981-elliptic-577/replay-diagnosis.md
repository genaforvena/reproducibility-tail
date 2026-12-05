# Replay diagnosis

The clean replay at 2026-12-04T12:51:23Z did not produce a numerical result. Its log records an HTTP 500 while fetching micromamba, no `/work/env16/bin/gfortran`, and `run_exit=127`. The recipe then printed `VALUE rj_2345 ` with an empty token and exited successfully, so the replay tool classified this as a changed clean replay. This is a failed toolchain setup, not evidence of a changed RJ value. The prior successful replay at 2026-11-27T12:25:19Z produced 0.1429757966715675.

The recipe now exits nonzero if the RJ driver produces no numeric value. The 2026-12-04 CHANGED entry and G5 failure are preserved. Per rerun duty, this CHANGED result is not replayed again. A future result disposition requires a separate authorized clean replay duty and successful toolchain fetch.
