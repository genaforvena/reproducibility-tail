# Original artifact failures retained

The archived README requests `model1()`, `getPhases()`, `calcTcTrans()` and `calcFullTrans(outTunnelObj=True)`. The unmodified CPC source cannot run under the host's Python 3.12.3 (`SyntaxError` at its Python 2 `raise Exception, ...` syntax); it was retried with Python 2.7.18.

Observed failures during the first Python 2 pass:

- Before computation, `generic_potential.py` raised `AttributeError: 'module' object has no attribute 'misc'` because it references `scipy.misc.factorial` without importing `scipy.misc`.
- After importing that submodule and changing `findMinimum`'s `X == None` check, NumPy raised `ValueError: The truth value of an array with more than one element is ambiguous` in `generic_potential.findMinimum` and then `transitionFinder.traceMinimum` (`dxdt != None`, `dxdt_next == None`). A later run reached the same defect in `transitionFinder.tunnelingAtT` at the check `lowPhases[i]["phi"] == None`.
- After replacing the observed `None` equality/inequality checks with identity checks, tunneling reached `pathDeformation._deltaDeform` and raised `TypeError: slice indices must be integers or None or have an __index__ method`. Inspection showed `pathDeformation.step` set `i = (npoints/nb) * .5` before using `slice(i)`; the compatibility patch explicitly converts that point index to `int`.

These are runtime/library compatibility defects, not changes to model equations, parameters, defaults or the registered value. The deterministic patch is `impl/compatibility.py`; each observation and subsequent successful run are preserved in `evidence/patched-run.log`, with the original unsupported-environment attempt in `evidence/original-attempt.txt`, `original-retry.log`, and `original-run*.log`.
