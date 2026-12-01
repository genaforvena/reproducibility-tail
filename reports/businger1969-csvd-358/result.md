# Algorithm 358 TEST01 result

- **Claim:** first (largest) singular value from the authors' fixed-seed TEST01 complex 5×5 matrix.
- **Published artifact reference:** `2.43285` in `Fortran/Sp/Drivers/res`; registered absolute tolerance `1e-5`.
- **Rerun:** `2.43285`.
- **Verdict:** reproduced, basis `patched` (build-only).

The registered archive fetched from `https://netlib.org/toms/358.gz` matched SHA256 `d20207f4e47c71f4e61d8b9d3d633949cf08fbbc53a383cd21a58d9b93bacac2`. The shipped `res` file matched its registered SHA256 `5c717c1ec40c736f7af6a4dde7d7774a62b17af4c2304bdf556c056643de085e`.

The authors' Makefile first failed with its default `f77` because no alias was installed. After installing GNU Fortran 16.2.0 in the sandbox and setting `F77=x86_64-conda-linux-gnu-gfortran`, it failed because `Makefile` asks for `src.f` in `Drivers` while the archive stores it in the sibling `Src` directory. The unchanged driver and routine then compiled directly from their shipped paths. Pre, mid and post manifests compared three source/build files and recorded no changes. The full driver output also runs TEST02; only the registered TEST01 scalar is judged, and that value equals the first value in the shipped reference.

**Rebuild and rerun:** `bash reports/businger1969-csvd-358/recipe.sh`. It fetches and verifies the archive, installs micromamba 2.10.0 with GNU Fortran 16.2.0 and Make 4.4.1 in the sandbox scratch area, tries the authors' Makefile, compiles the unchanged sources, and prints one `VALUE` line. The paper code runs only through `tools/sandbox.sh`.

A clean replay at `2026-12-01T09:35:36Z` agreed with the recorded value; a prior replay at `09:31:44Z` agreed as well. See `evidence/original-attempt.txt`, `evidence/preflight-no-compiler.txt`, `evidence/run-output.txt`, `evidence/shipped-res.txt`, the manifests, and the replay logs for the attempts and produced bytes.
