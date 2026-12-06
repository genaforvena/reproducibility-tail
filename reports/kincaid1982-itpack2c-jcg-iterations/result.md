# Algorithm 586: ITPACK 2C — JCG example

## Claim

The pre-registered claim in `queue/kincaid1982-itpack2c-jcg-iterations.json` (queue commit `345df1e`) is the exact number of JCG iterations for the article's printed four-variable symmetric sparse system, zero initial guess, and stated defaults. The article's Section Examples says: “JCG HAS CONVERGED IN 2 ITERATIONS.” The tolerance is exact equality (`tol_abs: 0`).

- Paper: 2 iterations
- Rerun: 2 iterations in each of two clean sandbox builds
- Difference: 0

**Verdict: reproduced. Basis: patched.** The authors' numerical source produced the result using a driver transcribed from the paper and a platform timer shim. The claim and tolerance were not changed.

## Original attempt (G1)

I fetched the authors' Netlib `src2c.f` and `tst2c.f`; both match their separately registered SHA-256 hashes. The untouched sources plus the authors' test driver failed to compile under GNU Fortran 16.2.0: the legacy `IRAND` calls collide with a modern intrinsic signature, and ITPACK's ten-argument `PERROR` calls collide with GNU's one-argument intrinsic. The full first failure is in `evidence/original-attempt.log`; an isolated `PERROR` diagnostic is in `evidence/compile-perror-collision.log`.

The first paper-example build avoided the `PERROR` name collision with `-std=f95`, then stopped at link because ITPACK's documented nonportable `TIMER` calls UNIX `ETIME`, which this environment does not provide (`evidence/pass1.log`). I supplied `ETIME` through `impl/etime.f`, using Fortran `CPU_TIME`; the paper marks this timer as nonportable, and elapsed time is not part of the registered claim.

## Fidelity (G2)

`impl/jcg-example.f` transcribes the paper's Section Examples driver (`.mishe-tauftauf/artifacts/scout/itpack/user2c.tex`, lines 846–870). The matrix, symmetric sparse arrays, right-hand side, zero initial guess, `NW=24`, `ITMAX=4`, `LEVEL=1`, `IDGTS=2`, `DFAULT` call, and `JCG` call follow the printed program. The only other new code is the timer shim described above. No matrix entry, tolerance, convergence limit, or output was tuned. `evidence/manifest.pre`, `.mid` and `.post`, created by `tools/verify_sources.py`, show the two added helper files and no edits to the authors' sources or build-tool rewrites; the generated patch record is in `result.json`.

## Command and environment

From the repository root, run:

```sh
bash reports/kincaid1982-itpack2c-jcg-iterations/recipe.sh
```

The recipe verifies the two Netlib source hashes and a pinned micromamba tarball hash, then installs the exact conda package URLs in `evidence/environment.explicit.txt`. It runs only through `tools/sandbox.sh`. The compiler is GNU Fortran (conda-forge gcc 16.2.0-7) 16.2.0. Build flags are `-std=f95 -fallow-argument-mismatch`.

The recipe prints one registered value line after two clean builds:

```text
VALUE JCG iteration count 2
```

Both output files, `evidence/run-pass1.txt` and `evidence/run-pass2.txt`, include `JCG HAS CONVERGED IN 2 ITERATIONS` and the solution vector `(2, 1, 1, 2)`. The estimated digits differ from the article's displayed estimates because this build uses modern single-precision machine precision; the registered exact iteration count and printed solution match.

## Evidence

- `evidence/fetch.log`, `evidence/environment.explicit.txt`: source hashes, compiler version, and resolved package URLs.
- `evidence/original-attempt.log`, `evidence/compile-perror-collision.log`, `evidence/pass1.log`: failed unmodified and initial workaround attempts.
- `evidence/recipe-fetch.log`, `evidence/recipe-original-attempt.log`, `evidence/recipe-run.log`: clean recipe rebuild and its recorded original attempt.
- `evidence/run-pass1.txt`, `evidence/run-pass2.txt`, `evidence/values.txt`: both values and the normalized claim output.
- `evidence/manifest.pre`, `evidence/manifest.mid`, `evidence/manifest.post`, `evidence/source-record.log`: source additions and generated patch record.

G1, G2, and G3 pass. G5 is pending the scheduled fresh replay; G6 does not apply to a reproduced result.
