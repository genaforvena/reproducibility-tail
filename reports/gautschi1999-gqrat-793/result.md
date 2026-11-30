# Algorithm 793 GQRAT — reproduction record

**Verdict: reproduced.** Basis: `patched` (build-only in the record sense: the authors' 26 source and build files are byte-identical before and after the build; three manifests prove it). The claimed value is the n=1, m=2 integral in the shipped `Fortran77/Drivers/Dp/res1`.

| item | value |
|---|---|
| claim | SUM printed by the unmodified Dp driver DPTEST1 at N=1, M=2, OM=1.1 |
| shipped reference | `0.33489746814958D+01` = `3.3489746814958` (registered `tol_abs = 1e-12`, fixed before the run) |
| ours | `0.33489746814958D+01` = `3.3489746814958` (`-O2`, GNU Fortran 16.2.0) |
| difference | `0`, i.e. 0% of the tolerance |
| evidence | `evidence/run-pass1-stdout.txt`, `evidence/run-pass1.log`, `evidence/stdout-sha256.txt` |

## Attempts

1. **G1 original attempt (failed, kept):** with the Fortran toolchain installed in the sandbox fetch step, the authors' unmodified `Fortran77/Src/Dp/src.f` and `Fortran77/Drivers/Dp/driver1.f` compile, but the documented link fails with undefined references to `d1mach_` and `i1mach_`, `link_exit=1` (`evidence/original-attempt-build.log`). `Doc/PackingList` names `SrcLibs:port` and `Doc/Makefile_dp` links `d1mach.o`; the archive ships no PORT library routines.
2. **Patch (missing dependency, not tuned):** `impl/d1mach.f` and `impl/i1mach.f` supply D1MACH's documented IEEE-double values (smallest, largest, relative spacing, radix spacing) and I1MACH's standard unit numbers (5 and 6), written before any numerical run. They live under `/work/impl`, outside the authors' tree; no author file is edited. The authors' sources link with them at `-O2`. Manifests `evidence/manifest.{pre,mid,post}` compare 26 files with zero changes; `verify_sources.py record` classifies the patch `build-only` (exit 0), so G2 needs no paper check.
3. **Run:** the unmodified driver prints all ten integral rows identical to `res1`; the claimed first row is `0.33489746814958D+01`. The shipped reference sha256 `47b6cc814b6169f67a70fe77a131686dbf978005096babccec361168f667f25b` matches the value registered by the scout. No claim or tolerance was edited. The small relative-error column differs in its last printed digit on rows 6, 7 and 10 (platform arithmetic), which is not part of the registered claim.

## Exact command and pins

- One command: `bash reports/gautschi1999-gqrat-793/recipe.sh`; it prints `VALUE rational_gauss_integral_n1_m2 3.34897468149580` and rebuilds from `https://www.netlib.org/toms/793.gz` every time.
- Archive: `793.gz`, sha256 `4954baa4bd810fed3667e2fec71114492077910babeb410a5bed16c25272d034`, checked on every run (`evidence/archive-sha256-check.txt`); the shell archive is cut at its `#! /bin/sh` line and unpacked in an empty tree (`evidence/unpack.log`).
- Compiler: GNU Fortran (conda-forge gcc 16.2.0-7) 16.2.0, installed with micromamba under `/work/env` in the sandbox's `--fetch` step; flags `-O2`; all author code executed only through `tools/sandbox.sh`.
- Data licence: Netlib CALGO archive under ACM TOMS redistribution terms (per the queue entry); no article was fetched.

## Gates and replay

G1 pass (failed original attempt logged before any patch), G2 `na` (build-only proof), G3 pass, G6 `na`, G5 set by `tools/replay.py --repo . --id gautschi1999-gqrat-793` from a clean scratch directory. The claim uses a shipped reference output rather than a number printed in the article; this shows the authors' code still computes what its authors saw on a modern compiler, not that a paywalled paper table was checked.
