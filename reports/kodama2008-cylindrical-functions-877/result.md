# Kodama (2008), TOMS Algorithm 877

## Claim

The bundled double-precision test program's Test 1, equation (1), reports a maximum Wronskian error of `2.36E-13` in its shipped output. This is the registered artifact-reference claim with absolute tolerance `5e-14`; the claim and tolerance were not edited.

## Outcome

**Verdict: reproduced (basis: original).** The authors' full program reports `2.05E-13`. Its absolute difference from the shipped value is `3.1e-14`, within tolerance. The archive's README directs users to concatenate `pack_bes.f95` followed by `test_program.f95`, compile, and run. The untouched sources compiled and all nine tests completed with exit 0.

## Original attempt and replay

The compiler was missing from the base sandbox, so gfortran 14.2.0 was installed in scratch during the network-enabled fetch phase. The archive hash matched the preregistered SHA256. The initial run took 21.95 seconds. A clean `tools/replay.py` run rebuilt from scratch in 79 seconds and returned the same value; G1, G3 and G5 pass. No source was modified.

The shipped output is preserved as `evidence/shipped-test_program_08.out` (SHA256 `53d63f9650e07ea3208b7a497cad9eb24aec084862f0c58f23eb363de64ed50a`). The original generated output is `evidence/original-test_program_08.out`; the full clean replay log is `evidence/replay-2026-12-01T133327Z.log`.

## Environment and command

- Sandbox: `tools/sandbox.sh`; Linux x86_64; micromamba 2.10.0; conda-forge `gfortran_linux-64=14.2.0`.
- Archive: `https://netlib.org/toms/877.zip`, SHA256 `b62faf3d8f6c467bb8889583b3a609a45b617921e2d864f0e8122d5907105e72`.
- Exact replay command: `bash reports/kodama2008-cylindrical-functions-877/recipe.sh`.
- The recipe emits `VALUE TEST1_EQ1_WRONSKIAN_ERR_MAX 2.05e-13`.
