#!/usr/bin/env python3
"""Build workaround for TOMS 934: rename the shipped complex-modulus helper.

The authors' F90/Src/bessel.f90 defines DOUBLE PRECISION FUNCTION ZABS(ZR,ZI)
and calls it with two real arguments.  Modern gfortran resolves ZABS to its
single-argument intrinsic and rejects every two-argument call ("Too many
arguments in call to 'zabs'").  This script renames that identifier, including
its definition, to ZABS_AMOS.  The shipped function body and all call
arguments are left untouched; it computes |CMPLX(ZR,ZI)| exactly as before.
"""
import re
import sys
from pathlib import Path

p = Path(sys.argv[1])
text = p.read_text(encoding="utf-8")
new, count = re.subn(r"\bZABS\b", "ZABS_AMOS", text)
if count == 0:
    raise SystemExit("no ZABS identifier found; patch did nothing")
p.write_text(new, encoding="utf-8")
print(f"renamed {count} ZABS identifiers to ZABS_AMOS in {p.name}")
