# SOFTSUSY3.2.2 — rerun status

## Verdict: blocked

The registered point-II Higgs-mass value was not measured. The queue/funnel evidence specifies the mSUGRA inputs `m0=400 GeV`, `M1/2=400 GeV`, `A0=0`, `tan beta=10`, `mu>0`, `mt pole=174.3 GeV`, `alpha_s(MZ)=0.119`, and `MX=1.9e19 GeV`. The authors' `softpoint.cpp` CLI accepts the extended form only when it also receives `mb(mb)` and `1/alpha(MZ)`. Neither value appears in the supplied pre-registration evidence. I did not select either by trying values until the result matched. The question and evidence request are recorded in `note-to-scout.md`.

The official CPC-imported archive was fetched and SHA-256 verified as `bcbdecc79667589835f615f534ca9a031902a436765f72c13ff0800288c2a6ee` (1,288,618 bytes). The authors' documented build first failed because the sandbox had no Fortran compiler. After installing GNU Fortran 16.2.0 in the sandbox, linking exposed missing `/lib64/libm.so.6` and `libmvec.so.1` paths. A scratch-only linker shim and library-path setting allowed `make` and the authors' `softsusy.x` smoke program to run. The smoke output differs from the archive's `outputTest`; the produced bytes and full diff are retained in `evidence/softsusy-smoke-2026-12-02.txt` and `evidence/smoke-reference-compare-2026-12-02.txt`. This is not a run of the registered point-II claim and supplies no `ours` value.

**Basis:** patched environment workaround. **Claim value:** UNKNOWN (`ours` is null). **Original attempt:** failed before a compiler was installed; later attempts and exact environment pins are preserved in `evidence/`.

The queue entry also lacks the archive hash field required by `tools/verify_sources.py record` to certify this linker workaround as build-only. Therefore G2 is recorded as fail while the benchmark is blocked; no hand-written patch record was added. The scout has been asked to add the archive hash without changing the registered value or tolerance.

Rebuild the authors' source and smoke test with `recipe.sh`. It intentionally prints no `VALUE` line because the benchmark inputs remain unresolved.
