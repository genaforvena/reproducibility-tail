#!/usr/bin/env python3
"""Prepare the TOMS EXAMPLE driver and apply the documented FRMATI API fix."""
import sys
from pathlib import Path

src_path, dst_path = map(Path, sys.argv[1:])
lines = src_path.read_text().splitlines(keepends=True)
if len(lines) < 8162 or not lines[6584].startswith("C-----TOMS TEST(MAIN PROGRAM)"):
    raise SystemExit("unexpected TOMS 685 archive layout")
if not lines[7525].startswith("C-----TOMS EXAMPLE (MAIN PROGRAM)"):
    raise SystemExit("unexpected TOMS EXAMPLE boundary")
if not lines[8162].startswith("C-----TOMS EXAMPLE.DAT"):
    raise SystemExit("unexpected TOMS EXAMPLE data boundary")
source = "".join(lines[:6584] + lines[7525:8162])
decl = "      INTEGER I, LNEXT, ITYPE, I1MACH\n"
call = "       CALL FRMATI(WI)"
if source.count(decl) != 1 or source.count(call) != 1:
    raise SystemExit("expected FRMATI declaration/call was not unique")
source = source.replace(decl, "      INTEGER I, LNEXT, ITYPE, I1MACH, FRMATI\n")
source = source.replace(call, "       WI = FRMATI(WI)")
dst_path.write_text(source)
