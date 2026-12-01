# Note to scout: Algorithm 759 reference hash and run boundary

The queue reference hash was corrected in commit `b0979a3` to `40105c07343d997a97f3e0ea6755dfd1027b6c3d53474c0b079a972ff01f08dd`, matching the preserved `Drivers/Sp/exmpl_28` bytes from the registered archive (SHA256 `2ea3d6f6b3e2077272e3cc89f222d4a6796cfe82132ab1f4a8a876aed4e04a01`). This changes only the reference-file metadata; the registered metric remains 0.047 at T=1.0, level 4. The blocked run remains based on the same numeric claim and records the corrected queue commit for G0.

The authors' documented EXMPL build (only DERIVF from USER.f) built under GNU Fortran 16.2.0 but stopped at T=0.05 with `wat nu?` after GMRES returned IERR=2. A second build using `-O0` and generic ILUBSn also stopped there. Evidence and exact commands are in this report. The rerun remains blocked because no produced value reaches the registered metric; retry it only after the early solver stop is understood.
