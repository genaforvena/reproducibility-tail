# Pashov et al. (2000): IPA test energy

**Verdict: reproduced. Basis: patched.** The claim and tolerance remain as registered in `queue/pashov2000-ipa-adlv.json` (queue commit `3360855c0c3162712ebd7c93c9d33443f299f14b`).

## Claim and result

The first computed-energy record for v=0, J=10 in the authors' shipped `TESTRUN.ZIP/Energout.tst` is `54.09668`, with tolerance `5e-6`. The run produced `54.09668`; the absolute difference is zero. A second clean recipe replay agreed with the record; an earlier replay stopped before running because of a recipe path typo and remains recorded as `not-run` in `result.json`. The preserved reference output has SHA-256 `a0aece92076b7bd314f40d34f63b77e8d131da73710e4f418f373b0053ff28fd`.

## Artifact and environment

The public archive was fetched inside the sandbox and matched the registered SHA-256 `1d0b460fc95bad58d333b90c545a694f527eb262e1484c35b600de2ceb707fa4`. It contains the authors' `SCHROED.FOR` and `IPA.FOR` sources and the bundled test inputs. GNU Fortran 9.5.0 from conda-forge was installed inside the sandbox from the pinned package URLs in `evidence/compiler-lock.txt`; micromamba's downloaded archive and extracted binary hashes are pinned in `recipe.sh`.

The default compiler mode rejected the source's legacy array-size argument mismatch. The successful build compiled the authors' programs separately in GNU Fortran legacy mode. The test data itself stayed byte-for-byte unchanged; symlink aliases in the scratch directory reproduce the case-insensitive and leading-space filename lookups used by the Windows-era package. Source manifests compared two source files and found no changes before or after the build. The compiler warning and failed default-mode attempt are retained in the evidence.

## Reproduction command

Run `bash reports/pashov2000-ipa-adlv/recipe.sh`. It downloads and verifies the registered archive, rebuilds the compiler environment, compiles and runs the authors' test under `tools/sandbox.sh`, compares the generated energy with the shipped reference, and prints `VALUE EOUT_V0_J10 54.09668`.

Evidence: `evidence/fetch-toolchain.log`, `evidence/original-attempt-recipe.log`, `evidence/manifest.{pre,mid,post}`, `evidence/produced-Energout.tst`, and `evidence/reference-Energout.tst`.
