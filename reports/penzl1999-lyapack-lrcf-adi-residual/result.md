# Penzl LYAPACK demo_l1 rerun

**Claim.** LYAPACK 1.0 guide, Appendix C.2.2: the `demo_l1` 400-dimensional finite-difference problem reaches a normalized Lyapunov residual of approximately `1.4e-15` after 43 LRCF-ADI steps. Registered tolerance: absolute `5e-16`.

**Result.** Could not reproduce under the tested GNU Octave environments. With Octave 10.3.0, the authors' demo plus the diagnostic shim stopped at 28 steps and produced `2.609518e-7`. With Octave 8.4.0, it stopped at 26 steps and produced `7.3956977918319252e-7`. Both are outside the registered tolerance. The discrepancy was confirmed in two environments; its specific cause within the numerical path remains unknown.

**Verdict:** `not-reproduced (cause: numerical-discrepancy)`  
**Basis:** `patched` — the original demo calls the removed `flops` diagnostic. A no-op compatibility shim restores execution; operation counts are unavailable and are not claimed. The iteration and residual calculations remain the authors' sources.

**Original attempt (G1).** After installing Octave in the sandbox, the unmodified `demo_l1.m` failed immediately with `flops undefined`. The failure is in `evidence/original-attempt.log`. Octave was absent before the required installation (`evidence/source-inspection.log`).

**Exact recipe command:** `./reports/penzl1999-lyapack-lrcf-adi-residual/recipe.sh`  
It fetches Netlib `lyapack.tar.gz` (SHA256 `ecedbb81fadfc68475659df9a4b18c64f8635d11d6fb0f56a288d49aef44eca4`), installs the SHA-pinned micromamba 2.10.0 and explicit conda-forge Octave 8.4.0 package lock, unpacks the authors' sources, and runs `demo_l1` in `tools/sandbox.sh` with network disabled. It prints one `VALUE Normalized Lyapunov residual norm in demo_l1 <number>` line. Two clean recipe invocations produced the same `7.3956977918319252e-07`; logs are `evidence/recipe-pass1.log` and `evidence/recipe-pass2.log`.

**Evidence and fidelity.** The registered queue file was not changed; its last commit is `fc8a28f584bdb29499e9fabee1702e8630a51e03`. `evidence/fetch.log` proves the archive hash. The authors' demo source and `flops` call sites are preserved in `evidence/source-inspection.log` and `evidence/flops-uses.log`; the guide context is in `evidence/guide-claim-context.log`. The registered problem and solver parameters match `demo_l1.m` (`n0=20`, `l0=15`, `kp=50`, `km=25`, `max_it=500`, `with_rs='S'`). The shim only replaces the flop counter used for diagnostic counts; it does not supply or change the problem, shifts, iteration stopping criteria, or residual. The shim is in `impl/flops.m`.

**Environment pins.** Recipe environment: GNU Octave 8.4.0, micromamba 2.10.0 (SHA256 `701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd`), exact package URLs in `evidence/environment-octave84.explicit`. Independent confirmation environment: GNU Octave 10.3.0 from conda-forge, installation transcript in `evidence/toolchain-install.log`. All paper code ran only through `tools/sandbox.sh`.
