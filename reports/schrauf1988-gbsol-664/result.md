# Schrauf (1988), Algorithm 664: Gauss algorithm to solve systems with large banded matrices

**Verdict: reproduced** (basis: patched, extraction). The registered artifact-reference claim is the bundled third test’s `GBSOL JERR` value, 1 with absolute tolerance 0.5. The six-test authors’ driver reports `JERR = 1` for M=21, NA=7, N=1000, matching the shipped sample output.

The registered archive SHA256 matched. The authors’ source and sample output share one file: compiling the complete file failed when the Fortran compiler reached the appended sample text. GNU Fortran 16.2.0 was installed in sandbox scratch. The recipe extracts source lines 1–1287 byte for byte, then builds and runs the authors’ original six-test driver. `tools/verify_sources.py` records the extraction proof. Two clean recipe runs emitted the same `VALUE GBSOL JERR, test 3 1` line. A separate clean replay at `2026-12-01T12:29:13Z` agreed with the recorded value; see `evidence/replay-2026-12-01T122913Z.log`.

- Queue registration commit: `6c5d3507e8d9f8fe87ee3cde3fdde8e37bd9c375`.
- Archive SHA256: `0c56194025ccab0cae2fb334d3ad6513f69f1b81b61088d7d28c8f86b6ee427c`.
- Build command: `/work/bin/micromamba run -p /work/fortran x86_64-conda-linux-gnu-gfortran -std=legacy -o /work/driver /work/pre/driver.f`, through `tools/sandbox.sh`.
- Toolchain: GNU Fortran 16.2.0 from conda-forge, installed with micromamba 2.10.0; package URLs are in `evidence/environment-explicit.txt`.
- Original compile failure: `evidence/original-attempt.log`. Extraction manifests, byte range, build output, full test output, and two clean recipe invocations are retained under `evidence/`.
- Rebuild recipe: `recipe.sh`.

The registered claim and tolerance were not changed.
