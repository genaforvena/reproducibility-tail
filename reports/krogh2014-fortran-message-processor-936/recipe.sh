#!/usr/bin/env bash
set -euo pipefail
ID=krogh2014-fortran-message-processor-936
URL=https://netlib.org/toms/936.zip
SHA=451050b09ec9c2039c58c9a33703c3457ecee3d8db4348abaa41311093001fb4
REF_SHA=befec4e15f415e72e8250b221b44329282f85fbbab08468c3463dd164da9efad
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
E="$here/evidence"
mkdir -p "$E"
exec > >(tee "$E/recipe-run.log") 2>&1
cd "$root"
rm -rf "$SCR"

# Fetch the registered archive and pinned compiler into scratch.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail
cd /work
curl -fsSL --retry 2 -o 936.zip '$URL'
echo '$SHA  936.zip' | sha256sum -c -
python3 -m zipfile -e 936.zip tree
curl -fsSL --retry 2 -o micromamba.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest
tar -xjf micromamba.tar.bz2 -C /work bin/micromamba
/work/bin/micromamba --version > micromamba-version.txt
/work/bin/micromamba create -y -q -p /work/env -c conda-forge 'gfortran=8.5.0'
/work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran --version | head -n 1 > toolchain-version.txt
/work/bin/micromamba list -p /work/env --json > conda-list.json
"

# Keep the authors' Makefile failure before using a source-preserving build command.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; cd /work/tree/936/Doc; set +e; make tmessy > /work/original-attempt.log 2>&1; rc=$?; set -e; printf "make exit=%s\\n" "$rc" >> /work/original-attempt.log; test "$rc" -ne 0'
sha256sum "$SCR/936.zip" | tee "$E/archive-sha256.txt"
sha256sum "$SCR/tree/936/Fortran90/Drivers/tmessy.out" | tee "$E/reference-sha256.txt"
test "$(sha256sum "$SCR/tree/936/Fortran90/Drivers/tmessy.out" | awk '{print $1}')" = "$REF_SHA"
cp "$SCR/936.zip" "$E/936.zip"
cp "$SCR/tree/936/Fortran90/Drivers/tmessy.out" "$E/reference-tmessy.out"
cp "$SCR/original-attempt.log" "$E/original-attempt.txt"
cp "$SCR/micromamba-version.txt" "$E/micromamba-version.txt"
cp "$SCR/toolchain-version.txt" "$E/toolchain-version.txt"
cp "$SCR/conda-list.json" "$E/conda-list.json"

# Manifests prove the authors' code and build files remain unchanged.
python3 -I tools/verify_sources.py manifest "$SCR/tree/936" > "$SCR/manifest.pre"
python3 -I tools/verify_sources.py manifest "$SCR/tree/936" > "$SCR/manifest.mid"

# Source-preserving build using the exact Fortran sources and default debug flags from Doc/Makefile.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; cd /work/tree/936/Fortran90/Drivers; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -ggdb -fcheck=bounds -finit-real=NAN -fopenmp -Wall -Wextra -Wno-compare-reals -o tmessy ../Src/precision_m.f90 ../Src/messy_m.f90 sample_m.f90 tmessy.f90'

python3 -I tools/verify_sources.py manifest "$SCR/tree/936" > "$SCR/manifest.post"
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail; cd /work/tree/936/Fortran90/Drivers; ./tmessy > /work/pass1.out 2>&1; ./tmessy > /work/pass2.out 2>&1'
cp "$SCR/pass1.out" "$E/pass1-output.txt"
cp "$SCR/pass2.out" "$E/pass2-output.txt"
cp "$SCR/manifest.pre" "$E/manifest.pre"
cp "$SCR/manifest.mid" "$E/manifest.mid"
cp "$SCR/manifest.post" "$E/manifest.post"
diff -u "$E/reference-tmessy.out" "$E/pass1-output.txt" > "$E/full-output-diff.txt" || true

python3 - "$E/pass1-output.txt" "$E/pass2-output.txt" <<'PY'
import re, sys
values = []
for path in sys.argv[1:]:
    text = open(path, encoding="utf-8").read()
    match = re.search(r"rdat\(1:6\) is:.*?r3=([^ ]+)", text)
    if not match:
        raise SystemExit(f"registered output line missing from {path}")
    values.append(match.group(1))
if values != ["17.123457", "17.123457"]:
    raise SystemExit(f"unexpected or unstable r3 output: {values}")
print(f"VALUE formatted r3 {values[0]}")
PY

python3 -I tools/verify_sources.py record --repo . --id "$ID" --pre "$SCR/manifest.pre" --mid "$SCR/manifest.mid" --post "$SCR/manifest.post" --command 'tools/sandbox.sh "$ID" -- bash -lc '\''set -euo pipefail; cd /work/tree/936/Fortran90/Drivers; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -ggdb -fcheck=bounds -finit-real=NAN -fopenmp -Wall -Wextra -Wno-compare-reals -o tmessy ../Src/precision_m.f90 ../Src/messy_m.f90 sample_m.f90 tmessy.f90'\'''
