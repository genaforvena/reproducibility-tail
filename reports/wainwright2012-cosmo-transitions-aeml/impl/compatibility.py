"""Apply narrowly scoped runtime compatibility fixes to CPC AEML_v1_0.

The archive uses scipy.misc.factorial without importing scipy.misc; older SciPy
exposed that submodule as a side effect. Its None checks use ==/!=, which raises
for array-valued operands under the recorded NumPy environment; identity checks
preserve the intended optional-value semantics. In pathDeformation.step, a
point-count index is multiplied by 0.5 and then used as a slice; explicitly
convert that index to int. These changes do not alter model equations, defaults
or parameters.
"""
from pathlib import Path
import re
import sys

root = Path(sys.argv[1])
for path in sorted(root.rglob("*.py")):
    original = path.read_text()
    updated = re.sub(r"==\s*None\b", "is None", original)
    updated = re.sub(r"!=\s*None\b", "is not None", updated)
    if path.name == "generic_potential.py":
        updated = updated.replace(
            "from scipy import optimize, interpolate\n",
            "from scipy import optimize, interpolate\nimport scipy.misc\n",
            1,
        )
    if path.name == "pathDeformation.py":
        updated = updated.replace(
            "i = (npoints/nb) * .5",
            "i = int((npoints/nb) * .5)",
            1,
        )
    if updated != original:
        path.write_text(updated)
        print("patched", path.relative_to(root))
