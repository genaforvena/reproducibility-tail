# TOMS 751 — Renka (1996), TRIPACK

**Verdict: reproduced** (basis `original`, grade A by the ledger). The registered
shipped-reference value was computed by the authors' own unchanged code.

## Claim

`queue/renka1996-tripack-751.json` registers one value from the shipped `RES`
member of Netlib `751.gz`, line 8: `     Maximum triangle aspect ratio =
0.480E+00`. `driver.f` writes it with `WRITE (LOUT,410) ARMAX`, where `ARMAX`
is the maximum aspect ratio (inscribed radius divided by circumradius) over the
Delaunay triangles built by `TRMESH` and measured by `TRMTST` on the driver's
12 hard-coded nodes, before `ADDCST` adds the constraint curve. Tolerance
5e-4 absolute, fixed by the scout at 2026-11-30T15:07:40Z before any run;
the value is an output of the triangulation, not an input constant, and no RNG
or clock enters that path.

- Ours: **0.48** (`0.480E+00`), difference **0**, zero margin of the tolerance.
- Basis: `original`; the authors' `driver.f` and `src.f` ran unmodified.

## What ran, and where the evidence is

Fetched `https://www.netlib.org/toms/751.gz` inside `tools/sandbox.sh --fetch`
and checked `sha256 d0ffe23c752698fc288affdba3efd2e4745661d4dee3fbdf277f2c04b33e436c`
(`evidence/fetched-sizes.txt`: 52693 gzip bytes). Gunzipped to a 213292-byte
shell archive with `sha256 3afdebc1ce3b1a903824156a2eb9cd2a04ff5f242f028bffb6a28bfc8bc67da3`.
The archive was **never executed**: `impl/shar_unpack.py` interprets only its
`cd` and `cat << 'SHAR_EOF' > name` commands and copies the four heredoc bodies
verbatim (`evidence/unpack.log`). The unpacked `RES`, `driver.f` and `src.f`
hashes match the scout's reference and the recipe's pins. The kept reference is
`evidence/reference/RES.txt`, 3742 B, sha256
`3e46d7d94355dd54828e6ce31d32317cc3293bbda738fc9d05ed8cb90367c381`.

G1 original attempt and pass 2, both through `tools/sandbox.sh` (read-only root,
no network, scratch on the spare drive):

```sh
gfortran -O2 -o /work/driver-as-is \
  /work/pre/unpacked/Drivers/Fortran77/Sp/driver.f \
  /work/pre/unpacked/Src/Fortran77/Sp/src.f
timeout 120 /work/driver-as-is          # writes RES in the working directory
# pass 2: fresh unpack of the same archive bytes, then -O0 into /work/run2/RES
```

`evidence/original-attempt.log` and `evidence/pass2-run.log` both record
`build_exit=0` and `run_exit=0`, with empty compiler and run stderrs and empty
driver stdout. Compiler: `GNU Fortran (conda-forge gcc 16.2.0-7) 16.2.0`,
installed by micromamba under the sandbox's `/work/env` during the fetch step;
no host toolchain was used. The archive's first line reads `C ALGORITHM 751,
COLLECTED ALGORITHMS FROM ACM.`; no further licence text is shipped in the
archive, so redistribution follows the Netlib/ACM terms under which it was
fetched.

`bash reports/renka1996-tripack-751/recipe.sh` prints:

```
VALUE Maximum triangle aspect ratio (shipped RES, TRITEST N=12) 0.48
```

The parser requires exactly one aspect-ratio line in each of the shipped
reference, the -O2 run's RES and the fresh -O0 run's RES, and requires all three
parsed values to agree before printing (`evidence/values.txt`).

## Negative results kept

None in the registered value. The three 3742-byte RES files are byte-identical:
`evidence/diff-pass1-vs-reference.txt`, `evidence/diff-pass2-vs-reference.txt`
and `evidence/diff-pass1-vs-pass2.txt` are all empty. This is a stronger result
than TOMS 446, whose modern output differed from its 1973 reference in formatting
and a separate TEST06 row. If a future clean replay changes this aspect ratio,
this verdict should be revisited.

## Rebuilding

`bash reports/renka1996-tripack-751/recipe.sh` fetches and hash-checks the
archive, installs the compiler if the scratch directory is empty, unpacks with
the text parser, builds and runs both passes and prints one `VALUE` line.
`tools/replay.py --repo . --id renka1996-tripack-751` wipes the scratch directory
and reruns the same recipe for G5.
