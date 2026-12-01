# alphaCertified Conic2 rerun

## Claim and verdict

The registered artifact-reference claim is that the bundled `Conics/Conic2` run certifies four distinct real solutions. The shipped reference is `evidence/shipped-reference.output` (SHA256 `8d07d2cc855867867a05e72821410a50279a54863dcbadfa755b6dae2db6dc65`). The rerun printed four, matching the registered tolerance of 0.5. Verdict: **reproduced**, basis **patched**.

## Attempt and environment

The original, unmodified `make` failed with exit 2 because its Makefile looks for `mpfr.h` in the absent `/home/MPFR_2_4_2/include` path (also expects GMP under `/home/GMP_4_3_2`). That failed attempt is retained in `evidence/original-attempt.log`.

The clean recipe fetched Netlib `921.zip` and checked its registered SHA256 (`8e1f311c531a1687fbbf1e14a283ad8c34acb061f34ab1b9c3923c0f53a705da`) and the reference output hash. In the sandbox it installed micromamba 2.10.0, GMP 6.3.0 and MPFR 4.2.1 from conda-forge, using GCC 13.3.0. The authors' source and Makefile were unchanged. A compiler shim removed only the Makefile's `-static` flag, since the pinned libraries provide shared objects; manifests before and after the setup compared 16 files with no changes. `tools/verify_sources.py record` classified this as build-only and G2 passed.

Build command: `make -C /work/921/Download/unpacked/Code COMP=/work/bin/gcc-no-static GMP=/work/env MPFR=/work/env 'LIB=-lm -L/work/env/lib -lmpfr -lgmp -Wl,-rpath,/work/env/lib'`.

Authors' run command: `cd /work/921/Conics && LD_LIBRARY_PATH=/work/env/lib /work/921/Download/unpacked/Code/alphaCertified Conic2.poly Conic2/nonsingular_solutions settings > /work/ours.output`.

Two clean recipe passes and a fresh replay each printed `VALUE Conic2_certified_real_distinct_solutions 4`. Logs and output are listed in `result.json`; the independent replay is recorded there with its timestamp.
