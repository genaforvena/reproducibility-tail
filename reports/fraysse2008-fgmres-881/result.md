# Algorithm 881: double-precision FGMRES driver

**Verdict: reproduced.** The registered claim is the outer iteration count `info(2)=11` for the deterministic double-precision test driver. The authors' shipped reference says 11, and the rerun reports 11 (absolute tolerance 0.5). The claim and tolerance are unchanged.

The authors' supplied `makefile` built all three default targets after the missing MPI, BLAS and LAPACK toolchain was installed inside the sandbox. The authors' `dDriver` then ran on the bundled `in.Driver.ref`. Basis: **original**. The first attempt, before the toolchain was complete, failed with `mpif90: No such file or directory`; that log is retained, and the same makefile succeeded after toolchain installation.

The computed full output is not byte-identical to the shipped output: some floating-point solution entries and the reported residual differ. The pre-registered claim is the integer iteration count only; it matches exactly. The computed and shipped outputs and a diff are kept in `evidence/`.

Exact command: `reports/fraysse2008-fgmres-881/recipe.sh`. It verifies archive SHA256 `b001474869a2fdb7243b88d80ed13f893fc882fe3c69c1c9a26a9570445fe49d`, installs the environment in sandbox scratch, runs the authors' unchanged makefile, and runs `dDriver < in.Driver.ref` through `tools/sandbox.sh`.

Environment pins: micromamba 2.10.0; GNU Fortran 16.2.0 (`gfortran_linux-64`, conda-forge); GNU Make 4.4.1; OpenMPI 5.0.11; BLAS 2.312; LAPACK 3.11.0. The complete resolved package list is in `evidence/environment-pins.txt`.

During recipe authoring, one initial SHA literal had a typo. The sandbox SHA check rejected the archive before extraction or execution; `evidence/recipe-fetch-failure.txt` preserves that result. The recipe was corrected to the queue's registered digest before the successful runs.

Evidence: `archive-check.txt`, `shipped-reference.txt`, `driver-input.txt`, `original-attempt-missing-mpi.txt`, `original-make.txt`, `build.log`, `driver-run.log`, `computed-driver.ref`, and `reference-diff.txt`.
