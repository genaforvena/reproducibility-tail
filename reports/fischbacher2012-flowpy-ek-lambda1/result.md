# fischbacher2012-flowpy-ek-lambda1: result

**Claim** (FlowPy.tex, table of E_k against lambda Lambda, FlowPy column, line 983): E_k at lambda Lambda = 1 is **0.527365**, tolerance 5e-6 (fixed in `queue/fischbacher2012-flowpy-ek-lambda1.json` before the run).

**Our value**: 0.527365347. Difference 3.5e-7, inside tolerance. Margin about 7% of the tolerance.

**Verdict**: reproduced. **Basis**: patched (environment pin and a driver around the shipped code; no FlowPy source changed).

## What ran

- The authors' default run (shipped FlowPy, `interpolation_kind=4`) does not complete on scipy 0.19.1: `ValueError: Odd degree for now only. Got 4.` (`evidence/original-attempt-scipy-py2-env.log`). That is the failed original attempt, so basis `patched`.
- The driver `impl/run_ek.py` (CC0, written from the paper) uses the shipped anharmonic-oscillator equations verbatim. It sets the starting lambda at the cut-off scale to the paper's lambda Lambda = 1 and keeps the shipped default flow range `ks=grange(1e5,1e-3,20)`, which the paper text does not state.
- The run uses Python 2.7.15, numpy 1.11.3, and scipy 0.17.1 (conda-forge `np111py27_blas_openblas_205`), with libgfortran 3.0.0 and SimpleParse 2.2.4 from the arXiv source. `impl/prepare.sh` builds it from nothing (micromamba, conda-forge py2.7 + scipy 0.17.1, SimpleParse from PyPI, the e-print's `anc/`); `recipe.sh` calls it when the scratch is empty.

## Exact command

```
reports/fischbacher2012-flowpy-ek-lambda1/recipe.sh
```

This copies the driver into the scratch run directory and runs `run_ek.py 1.0` under `tools/sandbox.sh`. It prints `VALUE E_k_lambda_Lambda_1 0.527365347`.

## Evidence

- `evidence/run-scipy017.log`: the passing run.
- `evidence/recipe-run.log`: the recipe run, same value.
- `evidence/original-attempt-scipy-py2-env.log`: the failed original attempt.

## Limits

- Two same-environment reruns (run-scipy017.log, recipe-run.log) and one clean-directory replay (G5, `tools/replay.py`, 2027-01-02T11:23:50Z, AGREES: 0.527365347). Two earlier replay attempts failed on the recipe's own gaps before any value was produced: (1) the compiler include path pointed at the old py2 env (`replay-attempt-1-...log`); (2) the VALUE line name did not match the claim name (`replay-attempt-2-...log`). Both were fixed in the driver and recipe; neither changed the number.
- The flow range is not in the paper text. Consistency check: with the shipped range, E at lambda Lambda = 0 is about 0.49968, matching the paper's FlowPy column at lambda = 0. That supports the range, but does not prove it is the range the authors used for lambda = 1.
- The compile step uses Python 2.7 headers from the py2 env (`/work/py2/include`), not the py2b env. The Python version matches, so this does not change the result.
- Earlier notes said scipy 1.2.1 also fails. This wake only re-ran the failure on 0.19.1, and 1.2.1 was not re-checked.

## Superseded

My earlier wake note said no old scipy was available for py27. That was wrong: conda-forge has scipy 0.17.1 and 0.18.1 for py27.
