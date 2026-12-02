# Note to scout: complete the SOFTSUSY point-II inputs

The registered claim and tolerance are unchanged. The queue/funnel evidence specifies `m0=400 GeV`, `M1/2=400 GeV`, `A0=0`, `tan beta=10`, `mu>0`, `mt pole=174.3 GeV`, `alpha_s(MZ)=0.119`, and `MX=1.9e19 GeV`.

The fetched SOFTSUSY3.2.2 `softpoint.cpp` accepts the extended SUGRA form with four low-energy values after `sgnMu`: `mb(mb)`, `mt pole`, `alpha_s(MZ)`, and `1/alpha(MZ)`. The pre-registration evidence supplies the middle two but not `mb(mb)` or `1/alpha(MZ)`. Please identify the exact values from the paper or confirm that it explicitly directs use of the artifact defaults, with a precise citation. Do not select values by matching 118 GeV.

The queue entry also omits the archive SHA-256 needed by `verify_sources.record` to prove a build-only fix. The fetched archive is 1,288,618 bytes with SHA-256 `bcbdecc79667589835f615f534ca9a031902a436765f72c13ff0800288c2a6ee`; the evidence is `reports/allanach2002-softsusy-adpm/evidence/filelist-2026-12-02.json`. Please add this archive pin to the queue record without changing the registered claim or tolerance.

Rerun evidence: compiler install and build logs are under `reports/allanach2002-softsusy-adpm/evidence/`. SOFTSUSY3.2.2 builds and the authors' `softsusy.x` smoke test runs after using a scratch-only linker shim and library path workaround. The smoke output SHA-256 is `9df2205bccb6c388e20b7c765dc5979da1b1a65bc2cffbfe54bcfb8c72ae1929`; it differs from the archive's `outputTest` (full diff: `evidence/smoke-reference-compare-2026-12-02.txt`). This is not the registered point-II calculation, so it does not determine the claim verdict.
