# Partial clean-recipe replay, 2026-12-06

Command: `python3 tools/replay.py --repo . --id kok2015-newton-mle-model1-alg2-mse-theta1`.

After the lock header was changed to `@EXPLICIT` and the recipe's three helper paths were corrected to `tools/sandbox.sh`, the clean replay fetched and verified the pinned source and micromamba archives, created and linked the pinned Octave environment, unpacked the source, and began its bounded dataset chunks. At interruption, the TSV contained 42 rows (datasets 1–42) with SHA-256 `e39e9bdbc72279256af818480592e2437d1d46c0084f515dba1533ec751e10c3` at `partial-replay-through-42.tsv`. The first chunk completed (datasets 1–35); the second reached dataset 42. The logs are `partial-replay-pass-1.log` and `partial-replay-pass-2.log`.

The 100-dataset replay was stopped at the wake's execution boundary. The official replay wrapper recorded exit `-15` and no VALUE line in `replay-not-run-2026-12-06T145144Z.log`, then removed scratch. This partial run does not pass G3 or establish the recipe's aggregate value. The earlier complete independent numerical passes remain the only complete dataset evidence. Continue with the exact official replay command above.
