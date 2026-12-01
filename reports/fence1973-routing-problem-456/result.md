# fence1973-routing-problem-456: result

**Verdict: reproduced.** Basis: **patched (build-only).**

## Claim

The claim is the integer route length for the first fixed case in the TOMS 456 driver: 15 nodes, start and end node 1, and five trials. The registered shipped-reference value is 291 with absolute tolerance 0.5. The reference file's SHA256 matches the registered hash.

## Our value

Both recipe runs printed route length 291, and each complete output matched the archive's shipped `res` byte-for-byte. A clean replay from empty scratch at 2026-12-01T15:15:19Z independently rebuilt and reran the driver, and agreed with the recorded value.

## Basis and original attempt

The authors' Makefile was tried unchanged in the sandbox; the default `f77` command was absent. Following G1, GNU Fortran 16.2.0 was installed in scratch with micromamba 2.10.0. Retrying the Makefile with `F77` set compiled the driver, then failed because the Makefile expects `src.f` beside the driver while the archive stores it under `../Src/`. The build workaround compiled the unchanged driver with the unchanged `../Src/src.f`. The pre, mid and post source manifests show no author source or build-file changes. The compiler command, exact environment package list and failed attempt logs are retained in `evidence/`.

The archive is Netlib `456.gz`, SHA256 `81a721f6df0e4e61c53fcdf39d85fb68376a2432021fca4e1dd7bd365ccaf35c`; the shipped reference SHA256 is `39f3a62a0e8cd4d83fc1a6a6d5face17ca4d46926b1e5c993e19c330a10723e4`. The article text was not read and the claim is explicitly an artifact-reference claim, not a value attributed to the paper.

## Exact command and environment

    bash reports/fence1973-routing-problem-456/recipe.sh

The recipe verifies both registered hashes, installs GNU Fortran 16.2.0 in the sandbox, extracts the archive there, compiles the authors' unchanged files, and runs the driver twice. It prints one `VALUE` line for the registered claim.

## Evidence

`reports/fence1973-routing-problem-456/evidence/` contains the archive, shipped reference, failed Makefile attempts, compiler pins, build manifests, both outputs, recipe log, and clean replay log.
