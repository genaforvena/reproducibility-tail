# TOMS 770 — Costantini (1997): shipped EXAMPLE 1 derivative reproduced

**Verdict: reproduced. Basis: original. Grade: A (authors' code, run clean).**

## Claim (pre-registered, not edited)

In the shipped `Drivers/Dp/RES` member of Netlib `770.gz`, under `EXAMPLE  N. 1`
and the table `VALUES OF THE FIRST DERIVATIVES AT THE KNOTS` / `I  D(I)`, the row
`0      -0.159087947`. This is the spline coefficient D(0) computed by the
authors' double-precision driver from the fixed 11 points in `data1` (`N=3`,
`K=1`, `OPT=210`, `EPS=KMAX=MAXSTP=0`); it is not an input value. Absolute
tolerance **1e-7**, fixed at registration 2026-11-30T14:08:51Z. Registered name:
`EXAMPLE 1 D(0) (shipped RES)`.

| value | paper (shipped RES) | ours | difference | tolerance |
|---|---|---|---|---|
| EXAMPLE 1 D(0) | -0.159087947 | -0.159087947 | 0 | 1e-7 |

## What ran

The gzip was fetched in the sandbox (`--fetch`) and checked against the registered
sha256 `a0dd6e64…f75c`; the gunzipped shell archive checked against
`bcba5a2d…cb62`. The shell archive was **never executed**: `impl/shar_unpack.py`
parses only `cd` and `cat << \SHAR_EOF > 'name'` constructs and copies heredoc
bodies verbatim. All eleven unpacked files were written; the four hashed members
registered by the scout all matched: `Doc/readme.doc` (`0bcd66ea…026a`),
`Drivers/Dp/driver.f` (`dcbcb986…586b3ea`), `Drivers/Dp/data1`
(`cf4bce4e…ac8947`) and `Drivers/Dp/RES` (`d708ce22…61ccb`). `Src/Dp/src.f`
hashed `d7f91531…db69`.

G1 ran the authors' own double-precision driver and source unchanged. The driver
reads `data1`/`data2` from its working directory and writes its output to `RES`
(its stdout is empty), so it was run in a fresh directory holding copies of the
authors' two data files; the shipped `RES` was kept aside first.

```
tools/sandbox.sh --fetch costantini1997-bvspis-770 -- sh -c '<curl, sha256 checks, gunzip, micromamba gfortran in /work/env>'
tools/sandbox.sh costantini1997-bvspis-770 -- sh -c 'export PATH=/work/env/bin:$PATH; cd /work/run1; gfortran -O2 -o /work/driver-as-is /work/pre/unpacked/Drivers/Dp/driver.f /work/pre/unpacked/Src/Dp/src.f; timeout 120 /work/driver-as-is'
```

`build_exit=0` and `run_exit=0` in `evidence/original-attempt.log`. The `RES`
written by the run is **byte-identical** to the shipped reference: both sha256
`d708ce22…61ccb`, 9468 bytes, empty diff in
`evidence/diff-pass1-vs-reference.txt`. The claimed row in the produced file is
`          0      -0.159087947`. Pass 2 repeated from a fresh unpack of the same
archive bytes with `-O0` in a separate directory; its `RES` is also byte-identical
to the reference, and `evidence/diff-pass1-vs-pass2.txt` is empty. Both passes
agree exactly at the nine printed decimals.

## Environment pins

- Source: `https://www.netlib.org/toms/770.gz`, sha256
  `a0dd6e64ff4b9577d695cf1afe84190b00ee20c2013026e645b3fe5141f7f75c`;
  gunzipped shell archive sha256
  `bcba5a2d68b989f3929561aa109d33a18ce132c1649a90cd94907dd88d01cb62`.
- Compiler: conda-forge gfortran 16.2.0 (`GNU Fortran (conda-forge gcc 16.2.0-7) 16.2.0`),
  installed into `/work/env` during the sandbox fetch step. No external libraries.
- Sandbox: `tools/sandbox.sh`, read-only root, network only during fetch, scratch
  `/mnt/mishe-scratch/reproducibility-tail/costantini1997-bvspis-770`, memory cap
  3 GiB, CPU 200%, time cap 3600 s. Disk floor at run time: 72.6 GiB free.
- Inputs: the five examples' data are literal constants in `driver.f`, `data1`
  and `data2`; no seed, clock or network use at run time.

## Evidence and replay

`reports/costantini1997-bvspis-770/recipe.sh` rebuilds from nothing and prints one
line per claimed value:

```
VALUE EXAMPLE 1 D(0) (shipped RES) -0.159087947
```

Evidence: `evidence/original-attempt.log`, `evidence/pass1-RES.txt`,
`evidence/pass2-run.log`, `evidence/pass2-RES.txt`, the three diff files,
`evidence/values.txt`, `evidence/reference/RES.txt`, `evidence/unpack.log`,
`evidence/pass2-unpack.log`, `evidence/checked-sha.txt`,
`evidence/gfortran-version.txt` and `evidence/recipe-run.log`.
Clean replay results are appended to `result.json` by `tools/replay.py`.
The first clean replay (2026-11-30T14:37:05Z) exited 1 at pass 2: that step compared a
`/work/reference-RES.txt` left in scratch by an earlier interactive run, which a clean
replay does not have. The recipe now copies the shipped `RES` to that path inside the
sandbox before the comparison; the failed attempt is kept in
`evidence/replay-not-run-2026-11-30T143705Z.log` and in `result.json` `replayed`.
