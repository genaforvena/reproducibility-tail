# Renka and Brown (1999), Algorithm 792

## Claim

The registered artifact-reference claim is the exact string `0.004865`, with `tol_abs=0.0000005`, at the final line of the node set 1 block in `Original/Fortran77/Drivers/Sp/res1_2` inside the pinned archive. The reference SHA256 is `2b2fb1ee4f8d6e40606c3cc0f74aebbc4fffb367952ed8101a9c4df397a48164`; the archive SHA256 is `6ae5ad98ef5624dbf46bfaa4e738729b2a230847137ab62adcf6aaf411e9487b`.

## Attempt and result

The authors' `Makefile.Sp` fails because its required `makefile.inc` is absent, including after sandbox-local GNU Fortran 16.2.0 was installed (`evidence/original-attempt-after-toolchain.log`). Compiling the unchanged author files with the pinned GNU Fortran compiler and running the included fixed input produced `res1_2`. Its SHA256 matches the shipped reference byte-for-byte (`evidence/produced-hash.txt`), and the output token is exactly `0.004865` (`evidence/produced-res1_2`). Two clean recipe runs each emitted `VALUE Mean SSE/SSM, node set 1, functions 1–10 0.004865` (`evidence/recipe-run-1.log`, `evidence/recipe-run-2.log`), establishing G3. A clean replay also agreed with the registered string (G5; `evidence/replay-2026-12-01T144315Z.log`). The result is **reproduced**, on a patched basis because direct compilation worked around the absent build include; the build-only source manifests are recorded in `evidence/manifest.pre`, `evidence/manifest.mid` and `evidence/manifest.post`.

## Rebuild and environment

`recipe.sh` fetches and verifies the public CALGO archive, installs or reuses sandbox-local GNU Fortran 16.2.0, builds unchanged author sources, and runs the fixed input. All author code runs through `tools/sandbox.sh`. The ACM archive's noncommercial research-use terms apply. Exact commands and pins are in `evidence/`.
