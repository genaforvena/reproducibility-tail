# Beu & Câmpeanu (1983): PRSWFN

## Claim and verdict

The registered claim is the authors’ table value for `R1(1.005)` at `M=0`, `L=0`, `C=1`: **0.94675**, with absolute tolerance `5e-6`. The reproduced value is **0.94675** (the test program prints `9.4675E-01`). Verdict: **reproduced**, basis **patched**.

The paper’s method section describes the radial function as a spherical Bessel series and gives the coefficient and eigenvalue procedures in equations (1)–(14). The appended test-run table contains the registered row and value. Full text: [author-uploaded paper PDF](https://www.researchgate.net/profile/Radu-Campeanu/publication/252665757_Prolate_radial_spheroidal_wave_functions/links/5a25f9640f7e9b71dd09d9ed/Prolate-radial-spheroidal-wave-functions.pdf).

## Artifact and environment

The original CPC ACEY archive was found in the [Elsevier Data Repository](https://elsevier.digitalcommonsdata.com/datasets/g5g4c8vytn/1), archive `acey_v1_0.gz`, SHA-256 `bd8fe5c7470bd87dcbdc6a0f3e21dbfc47b0434c9ff07149d8076dc565a554be`. The combined file contains deck metadata before the program and 8-column card sequence numbers. The modern compiler also rejects one source statement shifted two columns left and two `1.E 65` literals. The recipe prepares a corrected fixed-form copy by removing those deck records, dropping columns 73–80, shifting the one statement into the statement field, and joining the split exponent digits. This changes layout/literals only; the authors’ numerical statements and test driver are retained.

The original source first failed because the sandbox had no Fortran compiler. Following the G1 procedure, the recipe fetches Micromamba and installs `gfortran_linux-64=16.2.0=hf502a2e_4` from conda-forge inside the sandbox. The compiler reports GNU Fortran 16.2.0. Compilation uses `-std=legacy -ffixed-line-length-72 -fdefault-real-8`; the wider default real kind is needed for the source’s `1E65` overflow thresholds. The replay log records the complete explicit package URL list.

## Exact commands

The one-command rebuild and rerun is `bash reports/beu1983-prswfn-acey/recipe.sh`. Its sandboxed build/run command is:

```sh
/work/env/bin/x86_64-conda-linux-gnu-gfortran -std=legacy -ffixed-line-length-72 -fdefault-real-8 /work/source/PRSWFN.f -o /work/prswfn
/work/prswfn
```

The recipe checks the fetched archive hash, prints the target `VALUE` from the authors’ test deck, and records pre/mid/post source manifests. The successful clean replay is `reports/beu1983-prswfn-acey/evidence/replay-2026-12-01T182631Z.log`; it confirms the recorded value. The original compile failures and two early recipe handoff failures are preserved in `evidence/original-attempt.log` and the `replay-not-run` logs. The source change is classified `source`, not build-only.
