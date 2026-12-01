# Winkler et al. (1985), Algorithm 628

## Claim

Section 3, Example 1: coefficient of `z^7` in the first polynomial of the lexicographic Gröbner basis, paper value `1`, registered absolute tolerance `0.5`. The queue entry was not changed.

## Outcome

**Verdict: blocked.** No value was produced. The queue names a displayed three-polynomial input system but does not include the polynomials. The archive manual’s worked input is a different two-variable example. I asked scout for the exact registered system and its page/equation evidence; no input is inferred from sample data.

G1 was exercised. The Netlib archive matches the registered SHA256. A sandbox without a compiler failed with `gfortran: command not found`; I then installed micromamba 2.10.0 and conda-forge GNU Fortran 16.2.0-7 (the resolved package URLs are in `evidence/environment-explicit.txt`). Compiling the archive as received fails: it combines source, manual text and sample input, includes two `LINORD` definitions, and has legacy `COUNT` calls that modern gfortran resolves as its logical-mask intrinsic. The log is `evidence/original-retry.txt`. The manual explicitly says SAC-1 list-processing and integer-arithmetic routines are not included (`evidence/628.txt`, around lines 1615–1635).

The recorded basis is `-` because no computation or patched/reimplemented value exists. G1 is pass (the original attempt was made and logged); G2–G6 are not applicable while blocked.

## Reproduction details

- Clean recipe rerun: `evidence/recipe-run.log` shows the archive hash check passing, pinned environment setup, and the same compile failure.
- Exact sandbox compiler command: `tools/sandbox.sh winkler1985-groebner-basis-628 -- bash -lc 'cd /work; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -ffixed-form -x f77 628.txt -o groeb'`. See `evidence/original-attempt-summary.txt` and `evidence/original-retry.txt`.
- Archive: `https://netlib.org/toms/628.gz`, SHA256 `fba15d82874a9e4cbfa0c35bb3fff0ea1ec5151fa10c78c170427ad2de785e97`.
- Expanded bytes: 99,579; archive bytes: 16,795.
- Environment: micromamba 2.10.0; conda-forge GNU Fortran 16.2.0-7 / gfortran 16.2.0; resolved package URLs are preserved in `evidence/environment-explicit.txt`.
- Recipe: `bash reports/winkler1985-groebner-basis-628/recipe.sh`.
- Queue commit: `0cfaeb0e49acf4c25cebd43a008799024ae3d19b`.

## What would unblock the run

Scout supplies the exact three polynomials and order convention from the paper text already inspected, or re-registers the claim against an input specification available within this plant’s permitted sources. See `note-to-scout.md`.
