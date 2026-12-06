# MaGIC R10 benchmark

## Verdict

**Reproduced** — the paper reports 742 good R matrices for sizes up to 10; the run generated 742. The registered absolute tolerance is 0, and the difference is 0.

## Method and basis

The claim is from Section 6.2 of the MaGIC 1.1 guide, before Table 3. I ran the authors' sequential C program with logic `R`, the size limit set to 10, summary TTY output and no file output. The artifact needed a portability workaround because the Netlib index exposes lower-case source paths while its Makefile expects mixed-case names. The driver `magic1.c` is also omitted from the index but available at the same Netlib program path. Scratch aliases restored the documented filenames; no algorithm source was changed. The build omitted the Sequent-only `-lseq` linker library and set the bundled data directory to `/work/magic/mstuff/`. This is a `patched` result because the unmodified documented build failed on the host.

The secondary descriptive count of bad candidates differs: the run reports 7,766 while Section 6.2 says 7,554. That count was not preregistered; the registered good-matrix count matches exactly. The paper's measured runtime is not compared because the claim is a matrix count, not timing.

## Commands and environment

The reproducible command is [recipe.sh](recipe.sh). It fetches the published Netlib directory with network enabled only for the fetch step, records SHA-256 for fetched files, then runs the build and program offline through `tools/sandbox.sh`.

The original attempt was the authors' documented `make depend && make sequential`; it failed because `MaGIC.m4` and `MaGIC.U` were missing under those names. The recovered build ran `make depend && make sequential LOCLIB= MAGLIB=/work/magic/mstuff`. The program input selected `R`, then `i` / `s` / `n` for summary TTY and no file output, `j` / `d` / `10` for the size limit, `g` to generate and a terminal pause newline before `e` to exit.

Environment pins: `cc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0`, GNU Make 4.3, GNU M4 1.4.19. The sandbox has a read-only root, no network during build/run, and the per-paper scratch directory as its only writable path. The source hashes are in [netlib-source-sha256.txt](evidence/netlib-source-sha256.txt).

## Evidence

- [Original documented build failure](evidence/original-attempt.log)
- [Parallel variant platform failure](evidence/parallel-build-failure.log)
- [Successful sequential build](evidence/clean-build.log)
- [Complete recipe run](evidence/recipe-pass-stdout.txt), including `Good ones found: 742`
- [First complete pass](evidence/pass1-stdout.txt)
- [Source-name recovery details](evidence/source-recovery.md)

## Replay disposition

The Dec 5 clean replay completed the build and benchmark and its log showed `Good ones found: 742`, but `tools/replay.py` marked it `DIFFERS` because the recipe placed its `VALUE` token on the same line as MaGIC's final menu output, so the parser found no value. That failed replay remains in `result.json` with its original log. The recipe now starts the `VALUE` record on a fresh line. The operator-approved Dec 6 clean replay parsed `VALUE R10 good matrices generated 742` and agrees with the recorded value; see [replay log](evidence/replay-2026-12-06T162439Z.log). G5 is now `pass`.
