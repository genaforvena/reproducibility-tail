# Algorithm 934 (erricolo2013-mathieu-934)

## Claim

Registered in `queue/erricolo2013-mathieu-934.json` (claim commit `267e5a5`): the first block of the authors' shipped `F90/Drivers/RES` in `https://netlib.org/toms/934.zip`, the Mathieu angular function of even parity for `n=1`, `q=(-0.9,0.9)`, `x=1.0`. This is an `artifact-reference` claim: the oracle is the authors' own shipped output, not a value printed in the ACM article. Absolute tolerance `1e-10` on each component, fixed before the run.

- Paper's value (RES): `(0.3779270959195549, 0.1091782782532712)`
- Our value (Driver): `(0.37792709591955492, 0.10917827825327119)`
- Differences: `2.08e-17` and `1.11e-17`, both below `1e-10`.

**Verdict: reproduced. Basis: patched.** G1 failed, G2 pass (fidelity note below), G3 pass (two clean runs), G5 not yet replayed, G6 not applicable.

## Original attempts (G1, failed; kept in `evidence/original-attempt.log`)

1. The shipped `Doc/Makefile` invokes `F95=nagfor`. `make -f Makefile Driver` fails: `nagfor: No such file or directory` (exit 2).
2. The scout's documented route — compile the untouched authors' sources with gfortran — fails: `bessel.f90:191:11: Error: Too many arguments in call to 'zabs' at (1)`, repeated at all two-argument call sites. The archive does define `DOUBLE PRECISION FUNCTION ZABS(ZR,ZI)`, but modern gfortran resolves the name `ZABS` to its one-argument intrinsic.

No number was tuned: the patch addresses only that name collision.

## Patch and fidelity (G2)

`impl/rename_zabs.py` renames the identifier `ZABS` to `ZABS_AMOS` at 128 occurrences in the authors' `F90/Src/bessel.f90` — including the function definition and its declaration lines — and changes nothing else. The function body is the authors' own computation of the modulus of `CMPLX(ZR,ZI)` (`ABS`, the scaled `U*SQRT(1+(V/U)^2)` / `V*SQRT(1+(U/V)^2)` branches, and the zero case), unchanged byte for byte apart from the function name. Its shipped prologue states that it computes the absolute value or magnitude of a double-precision complex variable. No constant, input, convergence test or call argument was edited; `Driver.f90` still hard-codes `parity=0`, `der=0`, `n=1`, `q=(-0.9,0.9)`, `x=1.0`, `choice=1`. The three manifests (`evidence/manifest.pre`, `.mid`, `.post`) show exactly one modified source file, no additions or removals, and no build-tool rewrites; `record_exit=2` is the expected classification of a source patch, not a build-only patch. Therefore no build-only shortcut is claimed: the fidelity check is that the patch introduces no new numerical content and the registered comparison is against the authors' own RES output, not against a value chosen after the run.

## Exact command and environment

Recipe: `reports/erricolo2013-mathieu-934/recipe.sh`. Run it from the repository root:

```
bash reports/erricolo2013-mathieu-934/recipe.sh
```

Every paper-code step runs through `tools/sandbox.sh` (read-only root, no network except `--fetch`, scratch at `/mnt/mishe-scratch/reproducibility-tail/erricolo2013-mathieu-934`). The fetch step downloads `934.zip` from netlib and verifies `sha256 a713f88dc2e8757b24db6d3e5b04afd1b0a6d5cadf5a8439d9c848ce6ceec535`, the hash registered in the queue entry. It installs gfortran with micromamba under the sandbox's `/work/env`; the compiler used was `GNU Fortran (conda-forge gcc 16.2.0-7) 16.2.0`. Build: `gfortran -O2 -c constants.f90`, `port-90.f90`, `bessel.f90`, `feigen.f90`, `Blanch_Complex.f90`, then `gfortran -O2 -I../Src ../Src/*.o Driver.f90 -o driver` and `./driver < /dev/null > driver.out`. The recipe prints one `VALUE <name> <number>` line per registered value:

```
VALUE angular_re 0.3779270959195549
VALUE angular_im 0.10917827825327119
```

## Evidence

`evidence/recipe-run.first.log` and `evidence/recipe-run.log` are two clean passes; `evidence/values.first.txt` and `evidence/values.txt` hold their identical VALUE lines. `evidence/fetch.log` pins the archive hash and compiler version; `evidence/unpack.log` lists the 10 shipped files; `evidence/original-attempt.log`, `evidence/patch.log`, `evidence/build.log`, `evidence/record.log` and the three manifests record the failed original attempts, the rename, the build and the patch classification. The scratch directory is deleted after the report is committed.
