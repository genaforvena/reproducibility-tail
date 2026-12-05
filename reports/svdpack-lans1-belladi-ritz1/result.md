# SVDPACK LAS1 BELLADI first Ritz value

## Claim and verdict

The registered artifact-reference claim is the first computed Ritz value for the shipped BELLADI LAS1 sample: `-20.7867600616909`, absolute tolerance `5e-14`. The patched authors' sample printed `-2.07867600616909E+01` on two consecutive runs, which is `-20.7867600616909`; the difference is zero. Verdict: **reproduced**, basis **patched**.

## Original attempt and compatibility patch

I fetched the registered Netlib LAS1 source and sample files through `tools/sandbox.sh --fetch`. The source hash matched the registration. After installing the pinned GFortran toolchain inside the sandbox, the unmodified source did not compile: its timer helper calls `ETIME(TMP(1))` even though `TMP` is declared as a two-element array and GNU Fortran requires the array argument. The compiler error is preserved in `evidence/original-attempt-3.log`; the earlier compiler-name and extension attempts are also retained.

The recipe changes only that timer call to `ETIME(TMP)`, matching the array argument expected by GNU Fortran. The source comments identify `TIMER` as a user-supplied elapsed-time routine, and this value is used to report elapsed time. The program opens `LAI5` and `LAI7`; the recipe copies Netlib's lowercase file names to those uppercase names without changing their bytes. No Lanczos parameters, input data, or Ritz calculation were changed. The source diff is `evidence/timer-compatibility.patch`.

## Reference provenance

The queue registered `lao9` with SHA-256 `af555d9a21c1397cbf2876f2138f63dd5389b169107ff0afdd0e6ac77ff3a9a7`. At rerun time, `https://netlib.org/svdpack/lao9` returned SHA-256 `f255588b505c451f525afb111a0bf5fe67935b812ab954b79a164de6a1dea21c`. The fetched file is kept at `evidence/reference/lao9`; it contains the same registered first Ritz value. The recipe pins and checks the fetched bytes it used. This is a reference-file provenance drift; the queue claim and tolerance were left unchanged.

## Rebuild and evidence

Run `bash reports/svdpack-lans1-belladi-ritz1/recipe.sh`. It fetches the source, inputs, and current reference in the network-enabled sandbox stage, verifies their hashes, installs the explicit Conda package lock from `impl/conda-explicit.txt`, then builds and runs the patched sample twice in the no-network sandbox. Both runs must agree before it prints the `VALUE` line.

Environment pins: micromamba 2.10.0 (SHA-256 `701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd`); GNU Fortran 16.2.0 build `hf502a2e_4`; GCC 16.2.0 build `h0ab548f_4`; all 20 Conda packages are pinned by explicit URL in `impl/conda-explicit.txt`. The registered LAS1 source hash is `de86d9db55e39052f34b304c2d0d8f9724652626e083c44f702162a2082cde8c`; sample hashes and fetch output are in `evidence/fetch.log` and the recipe.

The first recipe run verified two agreeing program runs; its full output is `evidence/recipe-initial.log`, and a produced `LAO9` is kept at `evidence/patched-run-output-lao9`. Original and patched attempts are in the adjacent evidence logs. G5 remains `na`; this new result was not on the wake's replay-due list.
