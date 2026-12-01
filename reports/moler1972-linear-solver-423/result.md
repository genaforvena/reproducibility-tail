# Moler et al. (1972), Algorithm 423: Linear Equation Solver

**Verdict: reproduced** (basis: patched, extraction). The registered artifact-reference claim is the second solution component, 2.0 with absolute tolerance 5e-6. The rebuilt authors’ driver printed 2.00000, and its complete output matched the archive’s shipped `Fortran/Sp/Drivers/res` byte for byte.

The original `make Res` attempt first failed because `f77` was absent. GNU Fortran 16.2.0 was installed in sandbox scratch. The unchanged Makefile then exposed an archive path defect: it requests `src.f` beside the driver, while the archive puts the source in `Fortran/Sp/Src/src.f`. The build tree copies that exact 92-line source file to the expected location; `tools/verify_sources.py` records the extraction proof. The archive tree is not modified.

- Queue registration commit: `2ec4f06b3007619e4e5d0f524d87c998d2ec6be8`.
- Archive SHA256: `5c020b84d8b6b5c18e98793674ad2d4308bdee1a6d53bc5d5b58898046341560`.
- Build command: `make Res`, under `tools/sandbox.sh`, after extraction patch.
- Compiler: GNU Fortran 16.2.0 from conda-forge; micromamba 2.10.0. Resolved package URLs are in `evidence/environment-pins.txt`.
- Original failures and clean output comparison: `evidence/original-attempt.log`, `evidence/original-source-location-failure.log`, `evidence/build.log`, and `evidence/replay.log`.
- Recipe: `recipe.sh`.

The registered claim and tolerance were not changed.
