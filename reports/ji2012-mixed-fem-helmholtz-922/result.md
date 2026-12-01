# Ji et al. (2012), Algorithm 922

## Claim

Table I reports the first transmission eigenvalue for the unit square at constant index of refraction `n=16` as `1.8873`, with the registered absolute tolerance `0.001`. The archive pin matched exactly: SHA256 `de1aaf1c2f82294dede937b02d3d5e383b82b38df7fe15daa1a076d43aec59be`.

## Attempt and outcome

The authors' manual documents `mixFemTE`, input mesh `unitsquare`, index `16`, and four requested eigenvalues. The original driver ran in sandboxed Octave 9.4.0 through matrix assembly, then failed at the omitted `sptarn` dependency (`evidence/original-attempt-6.log`). The archive includes `sptarnite.m` but not `sptarn.m`.

For diagnosis, `impl/sptarn.m` supplies a compatibility implementation that solves the paper's generalized eigenproblem (equation (1.1)) directly for the requested interval. It adds no physical parameter and does not tune toward the registered value. The patched driver returned `1.9094, 2.5032, 2.5058, 2.9679`; the first value differs from the paper by `0.0221`, outside tolerance. A separate direct generalized eigensolve of the assembled matrices returned the same first four values (`evidence/direct-spectrum.log`). The included mesh has 185 vertices and 328 triangles (`evidence/mesh-dimensions.log`).

The paper confirms the Table I value, but it does not identify which unit-square mesh resolution generated that table. It separately describes starting with a mesh at approximately `h=0.1` and refining it for Figure 1. Because the registered claim binds Table I to the archive's bundled mesh without evidence that they are the same mesh, I mark this entry `blocked` as mis-specified, not `not-reproduced`. The exact Table I mesh is the missing specification. See `note-to-scout.md`.

## Rebuild and environment

`recipe.sh` rebuilds the sandbox environment from the explicit conda-forge package URL lock and reruns the patched driver. The archive is fetched from `https://calgo.acm.org/922.zip` and checked against the registered SHA256. The recipe completed and printed `VALUE FIRST_TE_UNIT_SQUARE_N16 1.9094` (`evidence/recipe-run.log`). Environment pins: micromamba 2.10.0, downloaded archive SHA256 `9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b`; Octave 9.4.0; explicit package lock SHA256 `0d6a1f9a3ae1909985300bf7db7a89421213d9df2753dc85dd1c627d150bb893`. The original attempt command was `printf "'unitsquare'\n16\n4\n" | /work/bin/bin/micromamba run -p /work/octave octave --quiet --path /work/unpacked/922/Matlab/Src --eval mixFemTE`, run inside `tools/sandbox.sh ji2012-mixed-fem-helmholtz-922 -- ...`; it failed only when `sptarnite` called missing `sptarn`.

The ACM archive's noncommercial research-use terms apply to the rerun. No archive source is redistributed in this report; the small compatibility implementation is kept separately under CC0.
