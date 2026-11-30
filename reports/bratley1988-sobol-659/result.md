# Algorithm 659 (Bratley & Fox 1988) — reproduction report

## Claim (registered, unmodified)

`queue/bratley1988-sobol-659.json`, registered 2026-11-30T12:12:00Z. Source: `artifact-reference`.
The first block of the shipped `Fortran77/Dp/Drivers/res` in `www.netlib.org/toms/659.gz`:

```
 DIMENSION =  20
 ATMOST =  10000
  EI =   1.01214821
```

The authors' `driver.f` initializes the Sobol generator with `INSOBL(FLAG,20,10000,TAUS)`,
calls `GOSOBL` 10000 times, and prints `SUM/ATMOST` for the integrand
`prod_j ABS(4*QUASI(j)-2)`. Tolerance fixed before any run: **1e-6 absolute**.
The analytic integral is `(1/2)^20 ≈ 9.5e-7`, so the shipped 1.012 cannot be
met without running the generator (G0).

## Verdict

**reproduced**, basis **original**, grade A.

| name | shipped | ours | difference | tolerance |
|---|---|---|---|---|
| `ei_20_10000` | 1.01214821 | 1.0121482137430844 | 3.74e-09 | 1e-06 |

The whole produced first block matches the shipped block; the shipped file prints
nine significant digits while gfortran's list-directed output prints sixteen,
so the value agrees to the precision the authors published.

## What was run

The authors' files were fetched from netlib in the sandbox, the archive sha256
was checked against the queue entry, and the shell archive was cut at its
`#! /bin/sh` line and run in an empty tree. `src.f` and `driver.f` were compiled
unmodified; no patch, stub or reimplementation was made. Input was the first line
of the shipped `data` file plus the driver's `0 0` stop:

```
printf "20 10000\n0 0\n" | ./test
```

One command rebuilds and reruns the whole thing: `bash reports/bratley1988-sobol-659/recipe.sh`.
It prints `VALUE ei_20_10000 1.0121482137430844`.

## Attempts and negative results

- First attempt on this host without a Fortran compiler: `gfortran: command not found`,
  exit 127 (`evidence/original-attempt-build.log`). Not a failure of the code.
- Following G1, gfortran was installed inside the sandbox during a `--fetch` step
  (micromamba, conda-forge). The direct compile then succeeded
  (`evidence/original-attempt-compile.log`), with only two warnings about the
  deleted Fortran 95 `H` edit descriptor in the authors' `WRITE` statements.
- The unmodified driver ran cleanly: `run exit=0`, `STOP RUN ENDS NORMALLY`.

## Environment pins

- Compiler: GNU Fortran (conda-forge gcc 16.2.0-7) 16.2.0, flags `-O2`.
- Runner: `tools/sandbox.sh` (read-only root, scratch on the spare drive, no network after fetch).
- Archive: `www.netlib.org/toms/659.gz`, sha256
  `819a914ef832bbeed0e8ca08f47acf2d270628f5f33f1c083bee57c58beec53c`
  (checked on every recipe run).
- Shipped reference: `Fortran77/Dp/Drivers/res`, sha256
  `20fd8f0b4281d38000157c1e37c8503a921cb0461654ff2eb4006b6e1e5bf3e7`, copied
  into `evidence/shipped-res.txt`.

## Evidence

- `evidence/original-attempt.log` — unmodified build, run and produced first block.
- `evidence/run-pass1.out`, `evidence/run-pass1.err` — driver stdout/stderr.
- `evidence/shipped-res.txt`, `evidence/shipped-res.sha256` — author-supplied oracle.
- `evidence/archive-sha256-check.txt`, `evidence/unpack.log` — fetch and unpack.
- `evidence/replay-*.log` — clean G5 replay from an empty scratch directory.

No claim, tolerance, gate or tolerance-bearing text was edited. The article itself
was not fetched; the oracle is the code's own shipped reference output, which is
weaker than a value printed in the paper.
