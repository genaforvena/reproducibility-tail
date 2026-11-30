# Algorithm 772 STRIPACK — reproduction record

**Verdict: reproduced.** Basis: `patched` (build-only in the record sense: the two authors' source files are byte-identical before and after the build; three manifests prove it). The claimed value is the latitude of the triangle-8 Voronoi vertex for node 1 in the shipped `Fortran77/Drivers/Sp/res`.

| item | value |
|---|---|
| claim | Voronoi latitude, node 1 / triangle 8, hard-coded 9-node sphere problem |
| paper / shipped reference | `73.826469` (registered `tol_abs = 0.001`, fixed before the run) |
| ours | `73.826462` (`-O2`, GNU Fortran 16.2.0) |
| difference | `-7e-06`, i.e. 0.7% of the tolerance |
| evidence | `evidence/run-pass1-res.txt`, `evidence/run-pass1.log`, `evidence/res-sha256.txt` |

## Attempts

1. **G1 original attempt (failed, kept):** with gfortran installed in the sandbox, the authors' unmodified `Fortran77/Src/Sp/src.f` and `Fortran77/Drivers/Sp/driver.f` compile but do not link: two `undefined reference to i1mach_` errors, `link_exit=1`. The driver calls `I1MACH(1)` and `I1MACH(2)` for its input and output units; `772.gz` does not ship that routine. Log: `evidence/original-attempt-link.log`.
2. **Patch (missing dependency, not tuned):** `impl/i1mach.f` supplies the PORT/SLATEC unit-number function from its documented specification (`I1MACH(1)=5`, `I1MACH(2)=6`), written before any run. The stub lives in `/work/impl`, outside the authors' tree; no author file is edited. The authors' `src.f` and `driver.f` link with the stub at `-O2`; the unmodified driver reads no input and writes `res`, `res_3.eps`, `res_4.eps` to its run directory. Manifests `evidence/manifest.{pre,mid,post}` compare 2 files with zero changes; `verify_sources.py record` classifies the patch `build-only` (exit 0), so G2 needs no paper check.
3. **Run:** the "Voronoi region for node 1" block prints latitude `73.826462` on all eight rows and ends `No errors encountered.` The shipped reference prints `73.826469`; its sha256 `f6c4679e65216d08b728ae6fda201345b822da3034fb83855da258d4618899d8` matches the value registered by the scout. No claim or tolerance was edited.

## Exact command and pins

- One command: `bash reports/renka1997-stripack-772/recipe.sh`; it prints `VALUE voronoi_lat_tri8_9nodes 73.826462` and rebuilds from `https://www.netlib.org/toms/772.gz` every time.
- Archive: `772.gz`, sha256 `a4b762a45aa02de47291d7ba1c1290ce3ff46fd1b9c33b1b44f85a2a5f6fa918`, checked on every run (`evidence/archive-sha256-check.txt`); the shell archive is cut at its `#! /bin/sh` line and unpacked in an empty tree (`evidence/unpack.log`).
- Compiler: GNU Fortran (conda-forge gcc 16.2.0-7) 16.2.0, installed with micromamba under `/work/env` in the sandbox's `--fetch` step; flags `-O2`; all author code executed only through `tools/sandbox.sh`.
- Data licence: Netlib CALGO archive under ACM TOMS redistribution terms (per the queue entry); no article was fetched.

## Gates and replay

G1 pass (failed original attempt logged before any patch), G2 `na` (build-only proof), G3 pass, G6 `na`, G5 set by `tools/replay.py --repo . --id renka1997-stripack-772` from a clean scratch directory. The claim uses a shipped reference output rather than a number printed in the article; this shows the authors' code still computes what its authors saw on a modern compiler, not that a paywalled paper table was checked.
