"""Extract the LMDER1 manual example from Netlib's paginated file06."""
from pathlib import Path
import sys

src, dst = map(Path, sys.argv[1:])
lines = src.read_text(errors="replace").splitlines()
start = next(i for i, line in enumerate(lines) if "DRIVER FOR LMDER1 EXAMPLE." in line)
end_marker = next(i for i, line in enumerate(lines[start:], start) if "LAST CARD OF SUBROUTINE FCN." in line)
end = next(i for i in range(end_marker + 1, len(lines)) if lines[i].strip().endswith("END"))
code = []
for line in lines[start:end + 1]:
    if "Page" in line:
        continue
    # Netlib's manual uses two leading columns for printer control and spacing;
    # remove them to recover the fixed-form Fortran shown in section 9.
    code.append(line[2:] if len(line) >= 2 else "")
dst.write_text("\n".join(code) + "\n")
print(f"source_lines={start + 1}:{end + 1} output_lines={len(code)}")
