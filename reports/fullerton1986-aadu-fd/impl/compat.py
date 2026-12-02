#!/usr/bin/env python3
"""Apply documented platform compatibility edits to the archived AADU source."""
from pathlib import Path

src = Path("/work/aadu.source")
lines = src.read_text().splitlines(keepends=True)
if len(lines) < 2100 or not lines[0].startswith("AADUFD,"):
    raise SystemExit("unexpected AADU source; refusing compatibility edits")
lines = lines[3:]
program = "      program main(tty,output=tty,tape6)"
if not any(line.startswith(program) for line in lines):
    raise SystemExit("expected authors' main program declaration not found")
for i, line in enumerate(lines):
    if line.startswith(program):
        lines[i] = "      program main\n"
        break

mach_start = next((i for i, line in enumerate(lines) if "data rmach(1)" in line.lower()), None)
if mach_start is None:
    raise SystemExit("expected Cray r1mach constants not found")
for i in range(mach_start, mach_start + 9):
    if i < len(lines) and "data rmach(" in lines[i].lower():
        lines[i] = "c     Cray octal constants replaced by equivalent host IEEE values.\n"

assignment = next((i for i, line in enumerate(lines) if line[:72].strip().lower() == "r1mach = rmach(i)"), None)
if assignment is None:
    raise SystemExit("expected r1mach assignment not found")
lines[assignment:assignment + 1] = [
    "      if (i.eq.1) r1mach = tiny(1.0)\n",
    "      if (i.eq.2) r1mach = huge(1.0)\n",
    "      if (i.eq.3) r1mach = epsilon(1.0)\n",
    "      if (i.eq.4) r1mach = 2.0*epsilon(1.0)\n",
    "      if (i.eq.5) r1mach = log10(2.0)\n",
]
Path("/work/aadu.compat.f").write_text("".join(lines))
