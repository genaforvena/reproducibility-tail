# robinson2002-r2d2lri-816 — reproduced

**Claim (pre-registered in `queue/robinson2002-r2d2lri-816.json`, source `artifact-reference`):**
the value of I30 printed by the authors' `r2d2lri_sample.cpp` for “Requested accuracy = 6 significant figures” in the `COMPUTATION OF I30 TO 2, 4, 6 AND 10 FIGURES` block of the shipped `C++/Dp/Drivers/res`. The integrand and requested accuracy are the authors'; the I1 block and the 2-, 4- and 10-figure blocks are outside the claim.

| | value |
|---|---|
| paper / shipped reference | `3.14159259152384e+00` |
| ours | `3.14159259152384e+00` |
| absolute difference | `0` |
| registered tolerance | `1e-08` (absolute; fixed before the run) |
| verdict | **reproduced** |
| basis | **patched (build-only)** |
| grade | B (authors' code with build fixes) |

## Exact command and environment

One command rebuilds and reruns everything: `bash reports/robinson2002-r2d2lri-816/recipe.sh` from the repository root. It fetches through `tools/sandbox.sh --fetch`, runs the code only through `tools/sandbox.sh`, checks the archive sha256 on every run, and prints `VALUE i30_6fig 3.14159259152384e+00`.

- Archive: `https://netlib.org/toms/816.gz`, sha256 `3f1ed69f1d9bf292f60a9f858a523f00e43be8dca368697f138ad7c2c9d6a83a` (checked by `sha256sum -c` in the recipe; `evidence/archive-sha256-check.txt`). The shar unpack prints three harmless `C: not found` lines from text above its shell section; all five files are present and listed in `evidence/recipe-run.log`.
- Compiler: `g++ (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0`; flags `-O2 -include /work/compat/prelude.h -I/work/compat -IC++/Dp/Src`. CPU/memory/time/disk sandboxed by `tools/sandbox.sh` (3 GiB, 200%, 3600 s, 2 GiB per file).
- Authors' build attempted as documented: `g++ -O2 r2d2lri.cpp r2d2lri_sample.cpp -o sample` in one directory holding the shipped `r2d2lri.h`, `r2d2lri.cpp` and `r2d2lri_sample.cpp`. It failed (`fatal error: iostream.h: No such file or directory`, `g++ exit=1`); the full log is `evidence/original-attempt-build.log`. This is G1: the authors' artifact was tried before any workaround.

## What the patch did

The 2001 sources use the pre-standard `<iostream.h>`, `<fstream.h>` and `<iomanip.h>` headers and rely on implicit declarations of the class's friend functions (`infinite`, three `max` overloads, `min`). Nothing in the authors' tree was edited. The recipe writes small compatibility headers and a prelude into `/work/compat`, outside that tree, and compiles the unmodified authors' files with `-include`. `tools/verify_sources.py record` printed:

```
patch kind build-only: compared 3; ours modified 0, removed 0, added 0; build tool modified 0, added 0, removed 0
```

The three manifests are `evidence/manifest.pre`, `manifest.mid` and `manifest.post`; the recorded build command is in `result.json` under `patch.build_commands`. Because the reference is the authors' own shipped output, no separate paper-text check is needed for this build-only patch.

## Evidence

- `evidence/shipped-res.txt` — the shipped `res` copied from the archive, sha256 `9bf7c708fd3f70e8929e0805196cb842669042a95b2a6855e33880d25c3c4a9e`.
- `evidence/run-pass1.out` — the unmodified sample's output. `evidence/compare-res.txt` is the full diff against the shipped reference: only two digits in the unrelated I1 block differ (`actual relative error is 2.8e-15` shipped versus `2.2e-15` here); the entire claimed I30 block matches byte for byte, including the error estimate, flag and evaluation count (2841).
- `evidence/build-run.log`, `evidence/run-console.log`, `evidence/original-attempt-build.log`, `evidence/recipe-run.log` — build, run, failed original attempt and full recipe transcript.
- `evidence/replay-2026-11-30T123611Z.log` — `tools/replay.py --repo . --id robinson2002-r2d2lri-816` wiped scratch, rebuilt from nothing and reported `AGREES: agrees with the record` in 5 s. `result.json` records `gates.G5 = pass` and the clean replay.

## Limits and provenance

This is an artifact match, not a value read from the ACM article: the article was not fetched and the scout registered the shipped `res` block as the oracle. It tests that the old C++ code still builds and produces its authors' own number on a modern compiler; it does not independently check the paper's text. The registered tolerance was not changed and no value was tuned. The queue entry's `code.archive_sha256` field was filled with the hash measured here, in a separate commit (`7a581b88f3f8861fc529ea56a59b5db71be8ce46`) that changes no claim field; `queue_commit` points at it.
