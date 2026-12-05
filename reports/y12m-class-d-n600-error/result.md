# Y12M class-d n=600 sparse solver reference

## Claim and verdict

The registered artifact reference is the first class-d case in Netlib's `y12m/ex/maind.d`: input `1 600 600 600 4 44 204`, with the first solve at `n=600`, `c=4`. The reported metric is `the largest error is: 1.12e-03`, defined by the driver as `max_i abs(b(i)-1.)`. The registered absolute tolerance is `5e-6`, half the reference's last printed unit.

The clean recipe rebuilt the environment and sources, ran the registered input twice from separate sandbox directories, and compared the complete outputs. Both runs print `1.12E-03` for the first case. Difference from the registered value is zero at the reference's recorded precision, within the registered `5e-6` tolerance. The verdict is **reproduced**, basis **patched**.

## Artifact and patch basis

The authors' driver (`maind.f`) and test reference (`maind.d`) were fetched from Netlib and match the registered SHA-256 hashes. The driver forms each right-hand side from the generated matrix row sums, calls `y12mae`, then computes the maximum absolute difference from one. The registered input and metric therefore agree with the driver and the shipped reference. The solver routines `y12mbe`, `y12mce`, and `y12mde`, along with the driver's `matre1` dependency, were fetched from the same public Y12M package.

The original compile could not link from the registered files alone because the published driver references those package routines and the nonstandard timing helper `itime`. After fetching the missing authors' routines, `itime` remained unavailable on this compiler. `impl/itime.f` supplies a compatibility function that returns zero; it is called only by `y12cck` for the printed elapsed-time field and is not used by matrix generation, the solver, or the claimed error calculation. The authors' numerical source and registered parameters were not changed. This is a source patch, so G2 was checked against the driver and the registered reference as described above.

## Reproduction command and environment

Run `bash reports/y12m-class-d-n600-error/recipe.sh`. It fetches the published Netlib sources, verifies the registered source and reference hashes, installs the explicit conda-forge environment, compiles inside `tools/sandbox.sh`, and runs the fixed input twice from separate working directories.

The environment uses GNU Fortran 16.2.0 (`conda-forge gcc 16.2.0-7`); all resolved package URLs are in `evidence/environment-lock.txt`. Build flags are `-std=legacy -fallow-argument-mismatch`. The recipe emits `VALUE class_d_n600_c4_max_error 1.12E-03`.

## Evidence

- `evidence/reference/maind.d` is the shipped reference, hash `88f4e154a55935f1635cfee6381b4789342e6a92117881d80e1f50fa26a1bbaa`.
- `evidence/source-hashes.txt` records every fetched source hash; the registered hashes match.
- `evidence/original-attempt-g1.log` records the unresolved dependencies in the registered source set. `evidence/original-attempt-no-timer.log` records the remaining `itime` link failure before the compatibility function.
- `evidence/pass1.log` and `evidence/pass2.log` are the two successful sandbox runs from the clean recipe. Both report the first-case error as `1.12E-03`; the recipe compared them byte-for-byte.
- `evidence/recipe-attempt-3.log` records a successful clean recipe invocation, including the pinned compiler version and `VALUE class_d_n600_c4_max_error 1.12E-03`.
- `evidence/environment-lock.txt` pins the compiler environment. `impl/itime.f` is the only new implementation code.

The redundant output-copy error is fixed in `recipe.sh`; the clean run now succeeds. G3 passes. The independent clean replay on 2026-12-05 rebuilt the environment and sources from scratch and emitted `VALUE class_d_n600_c4_max_error 1.12E-03`; it agrees with the recorded value. G5 passes. The replay log is `evidence/replay-2026-12-05T221125Z.log`.
