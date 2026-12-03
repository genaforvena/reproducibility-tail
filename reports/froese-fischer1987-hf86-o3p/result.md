# HF86 neutral oxygen 3P energy: reproduced (basis: patched, extraction)

## Claim

The paper's interactive HF86 test session reports the non-relativistic Hartree-Fock total energy for neutral oxygen, Z = 8, term 3P, configuration 1s(2) 2s(2) 2p(4), as **-74.80939845 hartree**. The pre-registered absolute tolerance is **1e-7 hartree** (queue claim commit recorded in `result.json`).

## Result

The two clean sandbox passes each report **-74.80939845 hartree**, difference **0** from the paper value. Verdict: **reproduced**. Basis: **patched**, with a mechanically verified single-range extraction of the authors' source listing. The program statements and the paper's numerical inputs were not edited.

## Artifact and original attempt

The registered CPC/Mendeley artifact is `aatk_v1_0.gz`, 54,774 bytes, SHA-256 `21e6c9144e1213a10ff7c7e23f662cc9f80b08ed2ab444db29eb99281ab901a` (the registered hash is also recorded in `queue/froese-fischer1987-hf86-o3p.json`). Its decompressed listing begins with two title lines and, after the Fortran `END`, includes VAX commands and embedded test transcripts. The original compile attempt on the listing as delivered fails on those non-Fortran lines; the full log is `evidence/original-attempt-compile.log`.

The extraction copies listing lines 3–4148, unchanged, to `hf86.f`. `tools/verify_sources.py record` identifies the patch as `extraction`: the pre manifest contains `aatk.f`; the mid manifest adds only `hf86.f`, whose hash equals that exact line range; the post manifest records no build rewrites. The paper's VAX compile/link instruction and the program's Fortran 77 declaration are reproduced in the article. The exact test input follows Table 2, case 1 (pp. 358–359), including the two leading spaces required by the source's `FORMAT(1X,A3)` menu read. The output appears in Table 3 and the printed test listing (p. 365). The input is preserved in `evidence/paper-session-input.txt`.

## Command and environment

The one-command rebuild and rerun is `reports/froese-fischer1987-hf86-o3p/recipe.sh`. It downloads the published Mendeley ZIP, verifies the registered inner gzip archive hash, installs micromamba 2.10.0 (SHA-256 `9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b`) in the sandbox, and creates the explicit GNU Fortran 9.5.0 environment pinned by `evidence/compiler-lock.txt` (SHA-256 `a3ca8d8c82ac96d3be496b2d3c16f659d4b6b84128ca44ae7dae8924af08d2ab`).

The recorded build command is:

```text
MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba run -p /work/fortran x86_64-conda-linux-gnu-gfortran -std=legacy -ffixed-line-length-72 -o hf86 hf86.f
```

Both compilation and execution go through `tools/sandbox.sh`. Each clean run feeds the same paper session input and extracts `Non-Relativistic` from the generated `HF.LOG`. The full logs and byte hashes are in `evidence/`; the recipe's output is `evidence/values.txt`.

## Gates

G1 original first: pass (failed original compile retained). G2: pass (verified one-range extraction). G3: pass (two equal clean runs). G5: pass (clean replay at 2026-12-03T03:39:54Z agrees with the recorded value). G6: not applicable.
