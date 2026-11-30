# Berry & Minser 1999, Algorithm 798 (modified Shepard interpolation)

## Claim (registered, unchanged)

`C++/Test12.nc.uu` in the 798.gz shar decodes to a classic netCDF file
(32112 bytes, sha256 `b02ebe0656c539a2fd6cd5bfae5ca7f6235baa1e4c942840e0c170e563881d51`).
Its variable `var1` at zero-based linear index 421 (grid point 2,2,2) holds
big-endian float32 bytes `ba1d77ce` = **-0.000600692699663341**.
Registered tolerance: **2e-6 absolute**. Source: shipped reference output,
not a number printed in the article. This value is produced by QSHEPM/QSMVAL
from the 4000 shipped nodes; the closed-form test-function-1 value at that
point is +1.0596e-5 (shipped `Test11.nc`), so it is not an echo of an input.

## Result

**reproduced**, basis **patched**, grade B.

| name | paper value | ours | difference | tolerance |
|---|---|---|---|---|
| `modified_shepard_var1_2_2_2` | -0.000600692699663341 | -0.000600692699663341 | 0 | 2e-6 |

The produced `Test12.nc` has the same length and the same four bytes at the
claimed offset as the decoded shipped reference.

## What was run

Exact command: `bash reports/berry1999-modified-shepard-798/recipe.sh`.
The recipe fetches and unpacks the archive, checks its sha256, attempts the
authors' unmodified build, applies the patch, builds, runs the authors'
driver with the shipped `input.3d.test` and DATA.test, then decodes and
compares. Every fetch or execution of the authors' code goes through
`tools/sandbox.sh`; system g++ 13.3.0 at `-O2`, system libnetcdf.

Original attempt: the documented `g++ -O2 -o interpo main.cc Interp.cc Net.cc
-lnetcdf` fails with `iostream.h: No such file or directory` (`build_exit=1`,
`evidence/original-attempt-build.txt`). Three compatibility headers were
placed under `impl/include/` (outside the authors' tree); `-D__libgxx_sys_resource_h
-include sys/resource.h` bypasses the obsolete libgxx `resource.h`.
One author line was changed: `Interp.cc:1649` declared three identical
parameter names `float DUM`, which modern g++ rejects; `Interp.h:85` declares
them unnamed and the body never uses them, so they became DUM1/DUM2/DUM3.
No numerical statement, input, claim or tolerance was touched. Manifests
pre/mid/post and the `verify_sources.py record` output are in `evidence/`.

The run writes all ten `Test*.nc` files; the driver then aborts at exit on
the authors' `delete [] Axes_Ranges` of a stack array, after output is
written and closed (`evidence/run-stderr.txt`). Timing lines on stdout are
excluded from the claim.

## Evidence

`evidence/Test12.nc.uu` (shipped uuencoded reference), the decoded
`evidence/Test12.nc.reference` (sha256 `b02ebe0656c...`), `evidence/Test12.nc`
(produced), and the clean replay log named in `result.json`.
`evidence/manifest.{pre,mid,post}`, `evidence/record.txt`,
`evidence/patched-build.txt`, `evidence/run-stdout.txt`,
`evidence/run-stderr.txt`, `evidence/Test12.nc.uu` (shipped reference),
`evidence/Test12.nc` (produced), and the clean replay log named in
`result.json`. The netCDF decoder is in `recipe.sh` (Python stdlib only).
