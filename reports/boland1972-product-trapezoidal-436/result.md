# TOMS 436 — Boland (1972): shipped TEST01 value reproduced

**Verdict: reproduced. Basis: original. Grade: A (authors' code, run clean).**

## Claim (pre-registered, not edited)

The shipped `res` member of Netlib `436.gz` prints, in the TEST01 table, the row
`10     2.65114` for `PTRAP(a=-4, b=4, n=10, fn00=1, gn00=1/(1+x*x))` with weight matrix
`AM(1,1)=AM(2,2)=2, AM(1,2)=AM(2,1)=1`. Absolute tolerance **5e-6**, fixed at registration
2026-11-30T13:57:29Z. Registered name: `TEST01 N=10 VINT (shipped res)`. The adjacent
`Exact: 2.65164` is the closed-form arctangent and is deliberately not the claim.

| value | paper (shipped res) | ours | difference | tolerance |
|---|---|---|---|---|
| TEST01 N=10 VINT | 2.65114 | 2.65114 | 0 | 5e-6 |

## What ran

The gzip was fetched in the sandbox (`--fetch`) and checked against the registered sha256
`1cfe373a…8bdb`; the gunzipped shell archive checked against `ffe03845…59da`. The shell
archive was **never executed**: `impl/shar_unpack.py` parses only `cd` and
`cat << "SHAR_EOF" > 'name'` constructs and copies heredoc bodies verbatim. All four
unpacked members match the scout's registered hashes, including `driver.f`
(`53d77f5a…29c5`), `src.f` (`8b234af9…81f6`) and `res` (`2a9e1a5f…9794`).

The authors' Makefile builds `driver` from `driver.f` and `src.f` and generates `Res` with
`./driver`. G1 ran that documented pair unchanged inside the sandbox:

```
tools/sandbox.sh --fetch boland1972-product-trapezoidal-436 -- sh -c '<curl, sha256 checks, gunzip, micromamba gfortran in /work/env>'
tools/sandbox.sh boland1972-product-trapezoidal-436 -- sh -c 'export PATH=/work/env/bin:$PATH; cd /work/pre/unpacked/Fortran/Dp/Drivers && gfortran -O2 -o /work/driver-as-is driver.f ../Src/src.f; echo build_exit=$?; timeout 120 /work/driver-as-is > /work/out-pass1.txt 2>/work/err-pass1.txt; echo run_exit=$?'
```

`build_exit=0` and `run_exit=0` in `evidence/original-attempt.log`. Its TEST01 N=10 row is
`      10     2.65114    `, matching the shipped reference exactly. Pass 2 repeated from a
fresh unpack of the same archive bytes with `-O0` in a separate directory;
`evidence/diff-pass1-vs-pass2.txt` is empty. Full stdout differs from `res` only by one
extra blank line at line 46, recorded in `evidence/diff-pass1-vs-reference.txt` and
`evidence/diff-pass2-vs-reference.txt`. All twenty printed VINT values agree at six
significant digits in both passes.

## Environment pins

- Source: `https://www.netlib.org/toms/436.gz`, sha256
  `1cfe373ad36d7d0accdf885be9ff8fbcbe4483eec4fedf61fa5262a6b3898bdb`.
- Compiler: conda-forge gfortran 16.2.0 (`GNU Fortran (conda-forge gcc 16.2.0-7) 16.2.0`),
  installed into `/work/env` during the sandbox fetch step. No external libraries.
- Sandbox: `tools/sandbox.sh`, read-only root, network only during fetch, scratch
  `/mnt/mishe-scratch/reproducibility-tail/boland1972-product-trapezoidal-436`, memory cap
  3 GiB, CPU 200%, time cap 3600 s. Disk floor at run time: 73.9 GiB free.

## Evidence and replay

`reports/boland1972-product-trapezoidal-436/recipe.sh` rebuilds from nothing and prints one
line per claimed value:

```
VALUE TEST01 N=10 VINT (shipped res) 2.65114
```

Evidence: `evidence/original-attempt.log`, `evidence/pass1-stdout.txt`,
`evidence/pass2-run.log`, `evidence/pass2-stdout.txt`, the three diff files,
`evidence/values.txt`, `evidence/reference/res.txt`, `evidence/checked-sha.txt`,
`evidence/gfortran-version.txt`, `evidence/unpack.log` and `evidence/recipe-run.log`.
Clean replay results are appended to `result.json` by `tools/replay.py`.
