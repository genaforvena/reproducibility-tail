# Müller and Grave (2009), Motion4D

**Claim:** Geodesic precession of the transported e1 tetrad vector after one circular orbit, using the authors' documented `m4dTestCircular 6` driver. The shipped reference is `105.444588` degrees.

**Our value:** `105.444588` degrees (difference `0`; registered absolute tolerance `1e-5`).

**Verdict:** reproduced. **Basis:** original. This is an artifact-reference result: the authors' expected-results file is the oracle because the registered claim uses the test output shipped with the source repository.

## Run

The authors' source snapshot at commit `77c9b0787ef9bfeffbba144e57e6c2a45e2c99c7` was fetched inside `tools/sandbox.sh --fetch`; its archive SHA-256 is `24243aff89afbf87889d9a113c83cf4dc2fa8d226d64b5cdcbd61fe9091c2f6d`. The reference file hash is `0838e8425ae20dccb41466bf0525e4b5d4da04b14936a6554800aa20b42c62d7`, matching the queue registration.

GSL was absent from the sandbox root. The recipe installs the pinned GSL 2.8 environment using the explicit conda-forge package list and micromamba 2.10.0. The build used CMake 3.28.3, GNU C++ 13.3.0, `COMPILE_TEST_PRGS=ON`, and `-std=c++11`. The authors' documented driver command `./m4dTestCircular 6` ran twice. Both passes printed the registered value and produced identical point-output bytes (SHA-256 `62cf5bb86ab443d078f3a0391daaccd33796d7635066990feb005214c9baa3a5`).

The driver returns status 1 explicitly after printing its final precession line (`test/testCircular/testCircular.cpp`, line 172). The recipe records and accepts this status only after finding the expected-format final line. No source was modified; no patch or reimplementation was needed.

## Exact recipe and commands

Run `bash reports/muller2009-motion4d-aeex/recipe.sh`. It fetches and verifies the pinned archive, installs the pinned environment inside the fetch sandbox, builds the authors' test driver, and runs two passes through `tools/sandbox.sh`. The build commands are `cmake -S /work/source -B /work/build -DCOMPILE_TEST_PRGS=ON -DCOMPILE_ALL_METRICS=ON -DCMAKE_CXX_FLAGS=-std=c++11 -DGSL_DIR=/work/env -DGSL_LIB_DIR=/work/env/lib` and `cmake --build /work/build --target m4dTestCircular -j2`; the run command is `./m4dTestCircular 6` (twice). It prints one `VALUE precession 105.444588` line per pass.

## Evidence

The original build and invocation are recorded in `evidence/original-run.log`; the explicit return status and produced output are in `evidence/run-status.log`. The exact two-pass clean recipe is in `evidence/recipe-run.log`. A separate clean replay on 2026-12-02 agreed and set G5 to pass; see `evidence/replay-2026-12-02T170354Z.log`. Archive, micromamba package archive, explicit environment lock, and the shipped reference bytes are retained under `evidence/`. The scratch run tree is disposable and will be removed after commit.
