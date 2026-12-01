# Winkler et al. (1985), Algorithm 628

## Claim

Section 3, Example 1: the coefficient of `z^7` in the paper's first displayed polynomial of the lexicographic Groebner basis is `1`, with registered absolute tolerance `0.5`. The queue entry and tolerance were not edited.

## Outcome

**Verdict: reproduced (basis: reimplemented).** The exact-rational calculation returns `1` for the registered coefficient. It also reproduces every coefficient in the paper's displayed univariate polynomial:

```text
z^7 - (1/2)z^6 + (1/16)z^5 + (13/4)z^4 + (75/16)z^3
    - (171/8)z^2 + (133/8)z - 15/4
```

The system transcribed from Section 3, Example 1 is:

1. `4x^2 + xy^2 - z + 1/4 = 0`
2. `2x + y^2z + 1/2 = 0`
3. `-x^2z + (1/2)x + y^2 = 0`

The paper says lexicographical ordering and names `x`, `y`, `z`, but does not state variable priority explicitly. The implementation uses `x > y > z`, inferred from the paper's displayed univariate polynomial in `z` under the usual convention. That inference and its evidence are recorded in `evidence/input-transcription.md`.

## Basis and method

The original Netlib archive was tried first and failed to compile as received. Its failed attempt remains in `evidence/original-retry.txt`; the archive mixes Fortran source, manual text and sample input, has duplicate `LINORD` definitions and legacy `COUNT` calls, and documents omitted SAC-1 routines. The pinned original attempt used micromamba 2.10.0 and GNU Fortran 16.2.0-7; the resolved package URLs are in `evidence/environment-explicit.txt`.

Because the original artifact did not run, `impl/groebner.py` implements Buchberger's algorithm with exact rational arithmetic from the paper's Example 1 system. It computes a reduced basis under lexicographic `x > y > z`; the basis includes the univariate polynomial printed by the paper. This supports consistency of the paper's description and claim, not successful execution of the authors' Fortran package. The univariate element's coefficient vector matches the paper's printed polynomial exactly. No coefficients, seeds or parameters were tuned.

## Reproduction details

- Exact command: `bash reports/winkler1985-groebner-basis-628/recipe.sh`
- Environment: sandboxed `/usr/bin/python3`, Python 3.12.3, standard library only; rational operations use `fractions.Fraction`.
- The recipe copies the implementation into `/mnt/mishe-scratch/reproducibility-tail/winkler1985-groebner-basis-628` and invokes it only through `tools/sandbox.sh` with no network.
- Two clean recipe runs produced the same full basis and `VALUE Leading coefficient of first basis polynomial 1`. Outputs are `evidence/recipe-run-1.out` and `evidence/recipe-run-2.out`; the captured sandbox run is `evidence/reimplementation-run.log`.
- Original archive: `https://netlib.org/toms/628.gz`, SHA256 `fba15d82874a9e4cbfa0c35bb3fff0ea1ec5151fa10c78c170427ad2de785e97`.
- Queue commit: `0cfaeb0e49acf4c25cebd43a008799024ae3d19b`.

G1 passed because the original artifact was attempted and its failure logged. G2 passed because the equations come from the paper and the complete printed polynomial matches exactly. G3 passed with two clean recipe executions. G5 remains `na` until the scheduled clean replay; `cross_check` remains `na` because no independent implementation was run. A reimplemented result without an independent cross-check remains grade D.
