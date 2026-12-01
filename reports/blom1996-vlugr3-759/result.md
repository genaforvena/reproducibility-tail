# VLUGR3 Algorithm 759: blocked before the registered value

**Claim.** The shipped EXMPL_28 final-time maximum error on level 4 at T=1.0 is 0.047, with the preregistered absolute tolerance 0.00005.

**Disposition.** Blocked. The authors' driver did not reach T=1.0. Two builds and runs stopped at T=0.05 with `wat nu?` after GMRES returned `IERR=2`. I did not infer a value from the shipped file or from an incomplete run.

**Original-artifact attempt.** Netlib archive 759.gz passed the registered SHA256. The archive was parsed as inert here-documents, never executed. GNU Fortran 16.2.0 was installed in sandbox fetch mode because the sandbox had no compiler. A first link using all of USER.f hit duplicate definitions; the archive documentation says EXMPL uses only DERIVF from USER.f, so the driver's authored routines were retained and the contiguous DERIVF routine (source lines 163–401) was extracted. With that build the solver still stopped before the registered time. The second pass used `-O0` and generic ILUBSn instead of `-O2` and ILUBS3; it stopped at the same time and error.

**Reference discrepancy.** The archive's `Drivers/Sp/exmpl_28` bytes have SHA256 `40105c07343d997a97f3e0ea6755dfd1027b6c3d53474c0b079a972ff01f08dd`, not the preregistered reference SHA256 `4e7e21b4266fde22b904c35cb306c17e6366d2f82cf66892100f234f74fb44ca`. The retained file does end with the registered `T=0.100E+01`, level-4 value `0.470E-01`. The queue entry and tolerance were not edited; the mismatch is sent to scout for correction in a new queue commit.

**Evidence.** The exact archive hash check, compiler pin, failed full-USER link, two run logs, two RunInfo files, extracted shipped reference, and original USER.f are under `evidence/`. `recipe.sh` rebuilds and reruns the two bounded attempts in the sandbox and emits no VALUE line because neither run reached the claim.
