# Brent MP sqrt(2) to 40 decimal places

**Verdict: reproduced** (basis `patched`). The authors’ TEST driver printed the registered exact string, `1.4142135623730950488016887242096980785697`, on two clean builds and runs. The full TEST output also matches all 33 constants in the authors’ `test1.f` expected-output comment.

The first sandbox attempt could not find `gfortran` (exit 127). After installing GNU Fortran 16.2.0 in the sandbox, the unmodified `mp.f` still failed to compile: `mpupw` declared `w` as one character and then sliced `w(2:4)`. The User’s Guide identifies `MPUPW` as machine-dependent (Sec. 6, p. 67) and gives conversion guidance (Sec. 9.2, p. 72). The patch changes that dummy to four characters, matching the package’s reported four characters per word. A small `ISTKPR` stub satisfies a missing stack-trace helper referenced only by `MPERR`’s fatal-error path. `test1.f` and its `places = 40` setting are unchanged.

A diagnostic build at `-O2` ended with `negative argument in call to mpsqrt` (exit 134). With `-O0`, the authors’ test completes normally and prints the expected results. The recipe records the exact source hashes, compiler environment, both clean outputs and build logs. See `evidence/` and `impl/` for the failed attempts, guide, and compatibility patch.

Exact build command: `LD_LIBRARY_PATH=/work/fortran/lib /work/fortran/bin/x86_64-conda-linux-gnu-gfortran -ffixed-line-length-none -std=legacy -fallow-argument-mismatch -O0 mp.f test1.f istkpr.f -o mp-test`; run command: `GFORTRAN_UNBUFFERED_ALL=1 timeout 300 ./mp-test`. Both run only through `tools/sandbox.sh`; `recipe.sh` rebuilds from Netlib sources and prints one `VALUE` line.
