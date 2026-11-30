#!/usr/bin/env python3
"""Unpack the Netlib CALGO 436 shell archive without executing it.

Only two shell constructs are interpreted: ``cd 'DIR'``/``cd ..`` and
``cat << "SHAR_EOF" > 'NAME'`` blocks (the delimiter may also be unquoted).
Bytes inside each heredoc are copied verbatim; no archive command runs and no
file content is edited.
"""
from __future__ import annotations

import pathlib
import re
import sys

CD = re.compile(r"^cd (?:\.\.|'([^']+)')$")
CAT = re.compile(r'^cat << "?(\w+)"? > \'([^\']+)\'$')


def unpack(archive: str, destination: str) -> int:
    lines = pathlib.Path(archive).read_text(encoding="utf-8", errors="replace").splitlines(keepends=True)
    root = pathlib.Path(destination).resolve()
    root.mkdir(parents=True, exist_ok=True)
    cwd = root
    count = 0
    i = 0
    while i < len(lines):
        line = lines[i].rstrip("\n")
        cd = CD.match(line)
        if cd:
            name = cd.group(1)
            cwd = cwd.parent if name is None else cwd / name
            cwd.mkdir(parents=True, exist_ok=True)
            i += 1
            continue
        cat = CAT.match(line)
        if cat:
            delimiter, name = cat.groups()
            body = []
            j = i + 1
            while j < len(lines) and lines[j].rstrip("\n") != delimiter:
                body.append(lines[j])
                j += 1
            if j == len(lines):
                raise SystemExit(f"unterminated heredoc for {name}")
            (cwd / name).write_text("".join(body), encoding="utf-8")
            count += 1
            i = j + 1
            continue
        i += 1
    print(f"unpacked {count} files into {destination}")
    return count


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("usage: shar_unpack.py ARCHIVE DESTINATION")
    unpack(sys.argv[1], sys.argv[2])
