#!/usr/bin/env python3
"""Extract the Fortran code units from the Netlib TOMS 729 text archive.

Usage: python3 -I extract_units.py SRC_729_TXT TIMING_F OUT_F

The archive is one text file: README prose, sample output, makefile text, then
the code. Fixed-form code lines are kept (comments, label+statement lines,
continuations); prose and sample-output lines are dropped. The unused dgetst
program is removed, and the archive's timing function is replaced by TIMING_F
(the only source patch; see impl/timing.f).
"""
import re
import sys

src, timing_path, out_path = sys.argv[1:4]
lines = open(src, encoding="latin-1").read().split("\n")


def is_code(line):
    if not line.strip():
        return True
    if line[0] in "cC*!":
        return True
    label, cont, stmt = line[:5], line[5:6], line[6:]
    if not re.fullmatch(r"[ 0-9]{5}", label):
        return False
    if cont not in (" ", ""):
        return bool(stmt.strip())
    s = stmt.strip()
    return bool(s) and (s[0].isalpha() or s[0] in "(*")


start = next(i for i, l in enumerate(lines)
             if re.match(r"^ {6}(program|subroutine|(real |integer |double precision )?function)\b", l))
code = [l for l in lines[start:] if is_code(l)]

hdr = re.compile(r"^ {6}(program|subroutine|(real |integer |double precision )?function)\b")
idx = [i for i, l in enumerate(code) if hdr.match(l)]
s = next(i for i in idx if re.match(r"^ {6}program dgetst", code[i]))
nxt = next(i for i in idx if i > s)
code = code[:s] + code[nxt:]

# replace the archive's timing function (header to its closing end) with the patch;
# TIMING_F "-" keeps the archive's own timing function (the original attempt)
t0 = next(i for i, l in enumerate(code) if re.match(r"^ {6}function timing\(\)", l))
t1 = next(i for i in range(t0, len(code)) if re.match(r"^ {6}end\s*$", code[i]))
if timing_path == "-":
    replaced = 0
else:
    patch = open(timing_path, encoding="latin-1").read().rstrip("\n").split("\n")
    code = code[:t0] + patch + code[t1 + 1:]
    replaced = t1 - t0 + 1

open(out_path, "w", encoding="latin-1").write("\n".join(code) + "\n")
print(f"units: {len(code)} lines; dgetst removed {nxt - s} lines; timing replaced {replaced} lines")
