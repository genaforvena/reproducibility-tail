#!/usr/bin/env bash
# Rebuild and rerun the authors' LUXTST / RANLUX source from the registered CPC archive.
# The archive combines the driver, RANLUX source, and its reference output in one text file.
# The two source ranges are stitched verbatim; this is a source patch, not a single-range extraction.
set -euo pipefail
ID=hamilton1997-ranluxi-1550
URL=https://elsevier.digitalcommonsdata.com/public-files/datasets/822ftv6ms5/files/07a5ebf2-e142-4d81-ae77-d8d3199fc0ef/file_downloaded
SHA=921a808c4f85880b2c7a910c8caeb20dd671fd44601f764345d18887f8361d2c
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
mkdir -p "$E"
cd "$root"

# Public artifact fetch and pinned GNU Fortran install occur inside the sandbox.
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; curl -fsSL -o /work/acpr_v2_0.gz '$URL'; echo '$SHA  /work/acpr_v2_0.gz' | sha256sum -c -; gzip -dc /work/acpr_v2_0.gz > /work/adfk; if ! test -x /work/env/bin/gfortran; then curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; mkdir -p /work/bin; tar -xjf /work/mm.tar.bz2 -C /work bin/micromamba; /work/bin/micromamba create -y -q -p /work/env -r /work/mamba -c conda-forge 'gfortran=16.2.0'; fi; /work/env/bin/gfortran --version | head -1 > /work/gfortran-version.txt; /work/bin/micromamba --version > /work/micromamba-version.txt"
tools/sandbox.sh "$ID" -- cat /work/acpr_v2_0.gz > "$E/acpr_v2_0.gz"
tools/sandbox.sh "$ID" -- cat /work/adfk > "$E/adfk"
tools/sandbox.sh "$ID" -- sh -c 'sed -n "426,501p" /work/adfk' > "$E/LUXTST.OUT"
tools/sandbox.sh "$ID" -- sh -c 'sed -n "2,83p;85,423p" /work/adfk' > "$E/LUXTST.f"
tools/sandbox.sh "$ID" -- cat /work/gfortran-version.txt > "$E/gfortran-version.txt"
tools/sandbox.sh "$ID" -- cat /work/micromamba-version.txt > "$E/micromamba-version.txt"
sha256sum "$E/acpr_v2_0.gz" "$E/LUXTST.OUT" "$E/LUXTST.f" > "$E/sha256.txt"

# G1: try the archive's single combined text file as shipped; this fails at its packaging markers/output.
tools/sandbox.sh "$ID" -- sh -c 'set +e; /work/env/bin/gfortran -x f77 -o /work/lux-original /work/adfk > /work/original-attempt.log 2>&1; echo ORIGINAL_EXIT=$?; exit 0' > "$E/original-attempt.log" 2>&1
tools/sandbox.sh "$ID" -- cat /work/original-attempt.log > "$E/original-attempt.log"

# Source patch: keep the complete LUXTST and RANLUX routines, omitting only separators and shipped output.
tools/sandbox.sh "$ID" -- sh -c 'sed -n "2,83p;85,423p" /work/adfk > /work/LUXTST.f'
# Build command: gfortran 16.2.0, GNU Fortran legacy mode.
tools/sandbox.sh "$ID" -- sh -c 'cd /work && /work/env/bin/gfortran -std=legacy -o /work/luxtst /work/LUXTST.f' > "$E/build.log" 2>&1
tools/sandbox.sh "$ID" -- sh -c 'cd /work && ./luxtst > /work/run1.out'
tools/sandbox.sh "$ID" -- sh -c 'cd /work && ./luxtst > /work/run2.out'
tools/sandbox.sh "$ID" -- cat /work/run1.out > "$E/run1.out"
tools/sandbox.sh "$ID" -- cat /work/run2.out > "$E/run2.out"

python3 - "$E/run1.out" "$E/run2.out" <<'PY'
import re, sys
name = "RANLUX RVEC(1), p=389, seed=1"
def value(path):
    text = open(path, encoding="utf-8").read()
    m = re.search(r"RANLUX luxury p=389,\s+1-\s+5:\s*\n\s*([0-9.]+)", text)
    if not m:
        raise SystemExit(f"registered value not found in {path}")
    return m.group(1)
a, b = value(sys.argv[1]), value(sys.argv[2])
if a != b:
    raise SystemExit(f"clean runs changed: {a} vs {b}")
print(f"VALUE {name} {a}")
PY
