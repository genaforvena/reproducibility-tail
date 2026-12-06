# Moshier 1989 — Cephes asin consistency

## Claim and result

- Registered claim: maximum relative error for `x = sin(asin(x))` over 10,000 pseudorandom arguments.
- Shipped reference: `2.13e-16`; tolerance: absolute `5e-19`.
- Measured: `2.9901596823127377e-16`.
- Verdict: **not reproduced** (numerical discrepancy), basis **patched**. Could not reproduce under these conditions.

The registered archive hash matched. The authors’ `make -f unix.mak mtst` attempt failed because `unix.mak` requires `airy.o`, but `airy.c` is absent from `cmath.tgz`. A focused driver then used the archived `asin.c`, `sin.c`, `drand.c` and `setprec.c`, following the target loop in `mtst.c` and consuming the preceding 20,000 random draws. A small compatibility wrapper maps the archived function-style `isfinite` call to the compiler intrinsic.

GNU C 13.3.0 on Linux x86_64 produced `2.9901596823127377e-16` with `-O2`. A separate `-O0` build produced the same value; both are about `8.60e-17` above the shipped reference, outside tolerance. The reason the archive’s stated typical IEEE result differs on this platform remains unknown.

## Rebuild and evidence

Run `reports/moshier1989-cephes-asin-consistency/recipe.sh`. It fetches and hash-checks the registered archive, records the failed original build, compiles the focused probe in the sandbox and repeats the primary run byte-for-byte before checking the alternate optimization build. Pins and outputs are in `evidence/gcc-version.txt`, `evidence/platform.txt`, `evidence/pass1.txt`, `evidence/pass1-repeat.txt`, and `evidence/pass2.txt`; the original build failure is in `evidence/original-attempt.log`. The shipped reference is retained in `evidence/reference-output.txt`.
