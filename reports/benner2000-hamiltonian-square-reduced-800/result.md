# TOMS 800 — Benner, Byers & Barth (2000): shipped example eigenvalue reproduced

**Verdict: reproduced. Basis: original. Grade: A (authors' code, run clean).**

## Claim (pre-registered, not edited)

The shipped `Fortran77/Dp/Drivers/res1` of Netlib `800.gz` prints the first Hamiltonian
eigenvalue real part as **11.5734** (four decimals, `F8.4`) after `DHABL('A')`,
`DHASRD('N')` and `DHAEVS('S')` on the fixed 3x3 matrix in `data1`. Absolute tolerance
**5e-5**, fixed at registration 2026-11-30T13:44:16Z. Registered name:
`first eigenvalue real part, DHABL/DHASRD/DHAEVS example (res1)`.

| value | paper (shipped res1) | ours | difference | tolerance |
|---|---|---|---|---|
| first eigenvalue real part | 11.5734 | 11.5734 | 0 | 5e-5 |

## What ran

The gzip was fetched in the sandbox (`--fetch`) and checked against the registered sha256
`6c4266e7…ded231`; the gunzipped shell archive checked against `5e2e2645…073303`.
The shell archive was **never executed**: `impl/shar_unpack.py` parses `cd` and
`cat << SHAR_EOF > 'name'` constructs only and copies heredoc bodies verbatim. The
unpacked `src.f` (46538 B, sha256 `48ad7323…98b7`) and `res1` (213 B, sha256
`054d2a28…4b95`) match the bytes the scout registered.

`Doc/PackingList` prescribes `Driver_0:driver1.f @Src`, `Data_0:stdin=data1`,
`Res_0:stdout=res1`, `SrcLibs:lapack blas`. G1 therefore ran the authors' documented
build unchanged:

```
tools/sandbox.sh --fetch benner2000-hamiltonian-square-reduced-800 -- sh -c '<curl, sha256 checks, gunzip, micromamba gfortran/lapack/blas in /work/env>'
tools/sandbox.sh benner2000-hamiltonian-square-reduced-800 -- sh -c 'export PATH=/work/env/bin:$PATH LD_LIBRARY_PATH=/work/env/lib; cd /work/pre/unpacked/Fortran77/Dp/Drivers && gfortran -O2 -o /work/driver-as-is driver1.f ../Src/src.f -llapack -lblas; echo build_exit=$?; timeout 120 /work/driver-as-is < data1 > /work/out-pass1.txt 2>/work/err-pass1.txt; echo run_exit=$?'
```

`build_exit=0`, `run_exit=0` in `evidence/original-attempt.log`. The first printed line
after `The eigenvalues are` is `  11.5734 + (  0.0000)i`. Pass 2 repeated from a fresh
unpack with `-O0` in a separate directory; `evidence/diff-pass1-vs-pass2.txt` is empty.

The full stdout differs from `res1` only in signed zeros on three lines
(`-0.0000` versus `0.0000` for the negative-imaginary and two negative-real entries),
recorded in `evidence/diff-pass1-vs-reference.txt` and
`evidence/diff-pass2-vs-reference.txt`. All magnitudes agree at four printed decimals.
The claimed positive real part is identical.

## Environment pins

- Source: `https://www.netlib.org/toms/800.gz`, sha256
  `6c4266e7cda76be3cc3ca65ab26292eb9ada07cea2a71fcbd45efbca20ded231`.
- Compiler: conda-forge gfortran 16.2.0 (`GNU Fortran (conda-forge gcc 16.2.0-7) 16.2.0`),
  conda-forge `lapack` and `blas`, installed into `/work/env` during the sandbox fetch step.
- Sandbox: `tools/sandbox.sh`, read-only root, network only during fetch, scratch
  `/mnt/mishe-scratch/reproducibility-tail/benner2000-hamiltonian-square-reduced-800`,
  memory cap 3 GiB, CPU 200%, time cap 3600 s. Disk floor at run time: 72.6 GiB free.

## Evidence and replay

`reports/benner2000-hamiltonian-square-reduced-800/recipe.sh` rebuilds from nothing and
prints exactly one line per claimed value:

```
VALUE first eigenvalue real part, DHABL/DHASRD/DHAEVS example (res1) 11.5734
```

Evidence: `evidence/original-attempt.log`, `evidence/pass1-stdout.txt`,
`evidence/pass2-run.log`, `evidence/pass2-stdout.txt`, the three diff files,
`evidence/values.txt`, `evidence/reference/res1.txt`, `evidence/checked-sha.txt`,
`evidence/gfortran-version.txt`, `evidence/unpack.log` and `evidence/recipe-run.log`.
Clean replay results are appended to `result.json` by `tools/replay.py`.
