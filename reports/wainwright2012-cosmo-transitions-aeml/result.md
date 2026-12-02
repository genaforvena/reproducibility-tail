# Wainwright (2012): CosmoTransitions

## Claim and result

Section 5.2 reports that the two-field `testModels.model1` example undergoes a high-temperature first-order transition at 128.1 GeV. The preregistered absolute tolerance is 0.05 GeV. Using the authors' archived CPC AEML_v1_0 source with narrowly scoped Python/SciPy/NumPy compatibility fixes, the computed nucleation temperature was **128.076971306 GeV**. The absolute difference is 0.023028694 GeV, or 46.1% of the tolerance. Verdict: **reproduced**; basis: **patched**.

## Attempts and environment

The unmodified CPC source was first attempted with the pinned Python 2 environment. It failed during the documented calculation: the package references `scipy.misc.factorial` without importing `scipy.misc`, compares array values to `None`, and uses a float as a slice index. The observed failures and the compatibility changes are detailed in `evidence/implementation-debug.md`; the original attempt is retained in `evidence/original-attempt.txt` and the adjacent original-attempt logs.

The compatibility patch only imports the expected SciPy submodule, changes optional-value checks to identity checks, and converts the path point index to an integer. It does not change model equations, parameters, defaults, or the registered claim. The driver invokes the README's `model1()`, `getPhases()`, `calcTcTrans()` and `calcFullTrans(outTunnelObj=True)` sequence.

Environment pins: Python 2.7.18, NumPy 1.16.6, SciPy 1.2.1, matplotlib 2.2.5. The recipe fetches and verifies the CPC archive and pinned Miniconda installer, creates the explicit environment, and runs only through `tools/sandbox.sh`. Full environment details are in `evidence/environment-pins.txt`, `evidence/conda-explicit.txt` and `evidence/pip-freeze.txt`.

## Evidence and gates

Two full recipe runs produced `VALUE high-temperature nucleation temperature 128.076971306`: `evidence/recipe-run-1-retry.log` and `evidence/recipe-run-2.log`. The clean G5 replay at `2026-12-02T03:58:22Z` independently returned the same value; its full log is `evidence/replay-2026-12-02T035822Z.log`. The paper parameter and method check is in `evidence/paper-check.log`; the model-default cross-check is in `evidence/model-input-check.log`.

G1 passes: the authors' artifact was tried first and its failed original behavior is logged. G2 passes: the compatibility changes and model inputs were checked against Section 5.2 and Table 1 of the paper. G3 passes: two clean recipe invocations agree. G5 passes: the clean replay agrees with the recorded value. G6 is not applicable because this is not a not-reproduced verdict.

Recipe: `reports/wainwright2012-cosmo-transitions-aeml/recipe.sh`.
