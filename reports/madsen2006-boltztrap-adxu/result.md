# Madsen and Singh (2006): BoltzTraP CoSb3 example

**Claim:** the first numeric row of the authors' shipped `CoSb3/CoSb3.trace`, S at Ef = 0.4048 Ry and T = 50 K, is 2.8991166e-6 V/K, with registered absolute tolerance 1e-10.

**Result:** reproduced. The authors' supplied static `BoltzTrap` executable ran through the shipped `x_trans` wrapper inside `tools/sandbox.sh` and printed the target row as `0.28991166E-05`. The first run exited 0 with `FORTRAN STOP TRANSPORT END`. The generated full trace has SHA-256 `fc4a157f4c3cd41f4661e8e5f37b9aef2114b6daff2f09dca626a2ca50dcb7cd`; it differs bytewise from the shipped file, while the registered numeric value matches exactly at printed precision.

**Basis:** original. The archive's shell wrapper initially could not start because this host lacks `/bin/csh`. After installing conda-forge `tcsh` in the sandbox, the unmodified wrapper and shipped executable completed. The archive Makefile also names Intel `ifc`, which is absent; the prebuilt executable meant no compiler build or source change was needed. Both failed initial attempts and the successful retry are retained in `evidence/`.

**Exact run command:** `tools/sandbox.sh madsen2006-boltztrap-adxu -- bash -c 'cd /work/unpacked/CoSb3; /work/tcsh-env/bin/tcsh -f ../NEW_BoltzTrap/x_trans BoltzTrap'`.

**Environment pins:** archive SHA-256 `b64d260e26c468015f82a44af148ae0ca1d11e7ecd92ffc9c2fd847beb31cbdd`; shipped prebuilt ELF 32-bit statically linked executable SHA-256 `bcb74890499aff59e716dbc4609f0980d75a02a1c7e0aa6972eda3a74d4c1b8d`; conda-forge `tcsh=6.24.16` (micromamba); sandbox limits from `tools/sandbox.sh` (3 GiB memory, 200% CPU, 3600 s max runtime). The recipe checks both registered archive and reference hashes before running.

**Evidence:** the exact shipped reference is `evidence/CoSb3.trace`; generated output is `evidence/produced-CoSb3.trace`; original failed invocations and the successful wrapper run are `evidence/original-attempt-failures.log` and `evidence/original-attempt.log`. The single-command clean rebuild-and-run recipe is `recipe.sh`.
