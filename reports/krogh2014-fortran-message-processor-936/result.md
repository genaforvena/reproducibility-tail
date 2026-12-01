# Krogh (2014), Algorithm 936: reproduced

## Claim and value

The registered artifact-reference claim is that the authors' fixed input
`17.123456789_rk` is formatted as `17.123457` for `r3` in the shipped
`tmessy.out`. The paper value is **17.123457**, our value is **17.123457**, and
the registered absolute tolerance is **1e-6**. The result is **reproduced** with
basis **patched**.

## Attempt and basis

The authors' `Doc/Makefile` was tried first in the sandbox and failed because
`tmessy.f90` is not present in the `Doc` directory (`evidence/original-attempt.txt`).
The recipe then built the unchanged Fortran sources with the authors' default
debug flags from the Makefile. Source manifests before and after the build show
no source or build-file changes (`evidence/manifest.pre`, `manifest.mid`,
`manifest.post`); this qualifies as a build-only patch. The driver produced the
registered value in two independent process runs, and both agree with the
shipped reference. The full driver output differs later at a table-format
example; the verdict covers only the single pre-registered value, with that
limitation recorded in `evidence/full-output-diff.txt`.

## Exact command and environment

Run the complete fetch, build and comparison recipe with:

```sh
reports/krogh2014-fortran-message-processor-936/recipe.sh
```

The archive is Netlib TOMS `936.zip`, SHA256
`451050b09ec9c2039c58c9a33703c3457ecee3d8db4348abaa41311093001fb4`.
The recipe used micromamba 2.10.0 and GNU Fortran 8.5.0 from conda-forge. Its
source-preserving build command is recorded in `result.json` under
`patch.build_commands`; it invokes `x86_64-conda-linux-gnu-gfortran` with
`-ggdb -fcheck=bounds -finit-real=NAN -fopenmp -Wall -Wextra
-Wno-compare-reals` on the authors' `precision_m.f90`, `messy_m.f90`,
`sample_m.f90` and `tmessy.f90`.

## Evidence

- The failed original Makefile attempt: `evidence/original-attempt.txt`.
- The pinned archive and reference bytes: `evidence/936.zip`,
  `evidence/archive-sha256.txt`, `evidence/reference-tmessy.out` and
  `evidence/reference-sha256.txt`.
- The two produced outputs: `evidence/pass1-output.txt` and
  `evidence/pass2-output.txt`; both print `r3=17.123457` for the registered
  input.
- Build-only source manifests: `evidence/manifest.pre`, `evidence/manifest.mid`
  and `evidence/manifest.post`.
- Environment pins: `evidence/micromamba-version.txt`,
  `evidence/toolchain-version.txt` and `evidence/conda-list.json`.
- Clean replay: `evidence/replay-2026-12-01T160633Z.log`; it reproduced
  `17.123457` in 75 seconds.
- Full-output limitation: `evidence/full-output-diff.txt`.
