# CALGO 900 Example0d EKF state

- **Claim:** The authors' shipped `Example0d` extended Kalman filter state at `t=4.4` is `1.14536462170984` (`queue/torres2010-kalman-900.json`, tolerance `1e-10` absolute).
- **Our value:** `1.14536462170984`.
- **Verdict:** reproduced.
- **Basis:** patched. The original Makefile failed because its `SRC` points to an absent `/home/torres/.../programs/src` path. The source archive includes `Fortran90/Src`; the build used that directory, installed MPI/BLAS/LAPACK/ScaLAPACK libraries, and `-fallow-argument-mismatch` for the legacy `mpif.h` calls. `tools/verify_sources.py record` classifies this as build-only: compare the stored manifests and `result.json` patch record.

## Run and evidence

The exact clean replay command was:

```sh
python3 tools/replay.py --repo . --id torres2010-kalman-900
```

It printed `AGREES` at `2026-12-01T09:12:21Z`. The replay recipe fetches `https://www.netlib.org/toms/900.zip`, checks SHA-256 `23ce886156d61a8df6c391d769fdea70c12f18c6e498fd99b7f0776fd88d4a24`, and installs GNU Fortran 16.2.0 plus OpenMPI, BLAS, LAPACK and ScaLAPACK with micromamba in sandbox scratch. The authors' unchanged Example0d source is built with `make compile` using the pinned environment and the build overrides recorded in `result.json`; `mpirun -np 1 ./example0d.exe` writes the result.

The produced value is line 45 of `evidence/computed-ekf.txt`; the authors' reference is `evidence/shipped-ekf.txt`, line 45. Both show `4.40000000000000  1.14536462170984`. Archive verification, toolchain install/version, the failed original Makefile attempt, build log, clean replay log and pre/mid/post source manifests are under `evidence/`.
