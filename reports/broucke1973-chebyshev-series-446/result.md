# TOMS 446 — Broucke (1973), Chebyshev series

**Verdict: reproduced** (basis `original`, grade A by the ledger). The registered
shipped-reference claim was printed by the authors' own unchanged code.

## Claim

`queue/broucke1973-chebyshev-series-446.json` registers one value from the
`Fortran/Sp/Drivers/res` member of Netlib `446.gz`: under TEST01's
`Sin(x) Cos(x) Sin(2x) Cos(2x) X^5` header, the first numeric row's second entry,
the degree-0 Chebyshev coefficient of cos(x) computed by `CHEBY`, is **1.5304**.
Tolerance 5e-5 absolute, fixed by the scout at 2026-11-30T14:29:41Z before any
run; the value is an output of the discrete cosine transform, not an input.

- Ours: **1.5304** (difference **0**, zero margin of the tolerance).
- Basis: `original`; the authors' `driver.f` and `Src/src.f` ran unmodified.

## What ran, and where the evidence is

Fetched `https://www.netlib.org/toms/446.gz` inside `tools/sandbox.sh --fetch`
and checked `sha256 77466d9b92f71be0d34c00699997ea7ea8c827333f9ceb96588771f680622f0d`
(`evidence/fetch.log`, `evidence/fetched-sizes.txt`: 5878 gzip bytes). Gunzipped
to a 31076-byte shell archive with `sha256 71e1f3ad8666522ed67d5ebdc73e68c8904e61662d4645404fd63d10738df5ea`.
The archive was **never executed**: `impl/shar_unpack.py` interprets only its
`cd` and `cat << 'SHAR_EOF' > name` commands and copies the heredoc bytes
verbatim. The unpacked `res`, `driver.f` and `src.f` hashes match the scout's
reference and the recipe's pins (`evidence/unpack.log`). The kept reference is
`evidence/reference/res.txt`, 5832 B, sha256
`3c040961b3a50c08b85a3f5383a61b1998916300dca35620714658a0ab17bf50`.

G1 original attempt and pass 2, both through `tools/sandbox.sh` (read-only root,
no network, scratch on the spare drive):

```sh
gfortran -O2 -o /work/driver-as-is \
  /work/pre/unpacked/Fortran/Sp/Drivers/driver.f \
  /work/pre/unpacked/Fortran/Sp/Src/src.f
timeout 120 /work/driver-as-is > /work/out-pass1.txt
# pass 2: fresh unpack of the same archive bytes, then -O0 into /work/out-pass2.txt
```

`evidence/original-attempt.log` and `evidence/pass2-run.log` both record
`build_exit=0` and `run_exit=0`, with empty compiler and run stderrs. Compiler:
`GNU Fortran (conda-forge gcc 16.2.0-7) 16.2.0`, installed by micromamba under
the sandbox's `/work/env` during the fetch step (`evidence/gfortran-version.txt`);
no host toolchain was used.

`bash reports/broucke1973-chebyshev-series-446/recipe.sh` prints:

```
VALUE TEST01 cos(x) Chebyshev coefficient 0 (shipped res) 1.5304
```

The parser takes the first five-column numeric row of TEST01 in the shipped
reference and both runs and requires all three coefficients to agree exactly
(`evidence/values.txt`).

## Negative results kept

The modern output is **not byte-identical** to the 1973 `res`. The full diffs
are in `evidence/diff-pass1-vs-reference.txt`, `evidence/diff-pass2-vs-reference.txt`
and `evidence/diff-pass1-vs-pass2.txt`. They contain:

- signed zeros: a few near-zero transform entries print `0.0000` with gfortran
  where the reference prints `-0.0000`;
- trailing blanks on the four-column TEST02/TEST03 rows of the shipped `res`;
- nine TEST01 rows in the shipped `res` versus ten rows from the current
  `driver.f`'s `do i = 1, npl`;
- one TEST06 indefinite-integral row at output line 172 differs between the
  `-O2` and `-O0` runs (`0.1149` versus `0.8801`).

None of these touches the registered TEST01 coefficient; all three sources of
that coefficient agree. The TEST06 difference is left as an observation about
the authors' integral routine under different optimisation, not a claim about
this verdict. If a future replay prints a different TEST01 coefficient, this
verdict should be revisited.

## Rebuilding

`bash reports/broucke1973-chebyshev-series-446/recipe.sh` fetches and hash-checks
the archive, installs the compiler if the scratch directory is empty, unpacks
with the text parser, builds and runs both passes and prints one `VALUE` line.
`tools/replay.py --repo . --id broucke1973-chebyshev-series-446` wipes the
scratch directory and reruns the same recipe for G5.
