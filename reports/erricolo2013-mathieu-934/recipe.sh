#!/usr/bin/env bash
# One clean run from the registered archive: fetch, unpack, original attempts, source patch, build, record.
# TOMS 934 (Erricolo & Carluccio 2013), Fortran 90. Claim: the first printed block of F90/Drivers Driver output,
# the Mathieu angular function Se, n=1, q=(-0.9,0.9), x=1.0, even parity; compared with F90/Drivers/RES
# (0.3779270959195549, 0.1091782782532712); abs tol 1e-10 (queue/erricolo2013-mathieu-934.json).
# Archive layout (checked read-only against scout's unpacked copy): 934.zip unpacks to 934/ with F90/Src,
# The shipped Makefile calls nagfor (absent here), and gfortran rejects the authors' ZABS calls:
# both original attempts are logged before the source-name patch. Driver's print is "is  (re,im)", which the VALUE regex matches.
set -uo pipefail
ID=erricolo2013-mathieu-934
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
URL=https://netlib.org/toms/934.zip
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E"
cd "$root"
exec > >(tee "$LOG") 2>&1
PATHSET='export PATH=/work/env/bin:$PATH'
SRC=/work/pre/934          # where the archive unpacks inside the sandbox (/work is $SCR on the host)

echo "== fetch: 934.zip (sha256 checked), gfortran via micromamba into /work/env"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; mkdir -p /work/dl; cd /work/dl
  curl -fsSL -o 934.zip '$URL'; sha256sum 934.zip | tee /work/dl/sha256.txt
  grep -q a713f88dc2e8757b24db6d3e5b04afd1b0a6d5cadf5a8439d9c848ce6ceec535 /work/dl/sha256.txt
  test -x /work/env/bin/gfortran || { curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; tar -xjf /work/mm.tar.bz2 -C /work bin/micromamba; /work/bin/micromamba create -y -q -p /work/env -r /work/mamba -c conda-forge gfortran; }
  /work/env/bin/gfortran --version | head -1; echo fetch_ok" > "$E/fetch.log" 2>&1 || { echo "FETCH-FAILED"; cat "$E/fetch.log"; exit 1; }
cat "$E/fetch.log"

echo "== unpack (into /work/pre, giving /work/pre/934/...) and manifest.pre (before anything else touches it)"
tools/sandbox.sh "$ID" -- sh -c "set -e; rm -rf /work/pre && mkdir -p /work/pre && cd /work/pre && python3 -c 'import zipfile; zipfile.ZipFile(\"/work/dl/934.zip\").extractall(\"/work/pre\")'; find /work/pre -type f | sort" > "$E/unpack.log" 2>&1
cat "$E/unpack.log"
python3 -I tools/verify_sources.py manifest "$SCR/pre" > "$E/manifest.pre" || { echo "manifest.pre failed"; exit 1; }

echo "== G1 original attempt 1: the shipped Doc/Makefile (F95=nagfor), as documented; logged whatever it does"
tools/sandbox.sh "$ID" -- sh -c "$PATHSET && cd $SRC/Doc && make -f Makefile Driver; echo original_make_exit=\$?" > "$E/original-attempt.log" 2>&1
echo "== G1 original attempt 2: scout's documented gfortran compile of the untouched authors' source"
tools/sandbox.sh "$ID" -- sh -c "$PATHSET && cd $SRC/F90/Src && gfortran -O2 -c bessel.f90; echo original_gfortran_exit=\$?" >> "$E/original-attempt.log" 2>&1
cat "$E/original-attempt.log"
# Both fail here: nagfor is absent, and gfortran rejects the shipped two-argument ZABS calls.

echo "== source patch: rename the shipped ZABS identifier (gfortran intrinsic collision), cut from the fetched archive"
cp "$here/impl/rename_zabs.py" "$SCR/rename_zabs.py"
tools/sandbox.sh "$ID" -- sh -c "$PATHSET && python3 /work/rename_zabs.py $SRC/F90/Src/bessel.f90" > "$E/patch.log" 2>&1 || { echo "PATCH-FAILED"; cat "$E/patch.log"; exit 1; }
cat "$E/patch.log"

echo "== manifest.mid (after the source patch, immediately before the build)"
python3 -I tools/verify_sources.py manifest "$SCR/pre" > "$E/manifest.mid" || { echo "manifest.mid failed"; exit 1; }

echo "== build (patched authors' sources, gfortran -O2; module order from the use statements in F90/Src)"
tools/sandbox.sh "$ID" -- sh -c "$PATHSET && cd $SRC/F90/Src && set -e && gfortran -O2 -c constants.f90 && gfortran -O2 -c port-90.f90 && gfortran -O2 -c bessel.f90 && gfortran -O2 -c feigen.f90 && gfortran -O2 -c Blanch_Complex.f90 && cd ../Drivers && gfortran -O2 -I../Src ../Src/*.o Driver.f90 -o driver && ./driver < /dev/null > driver.out; echo build_exit=\$?; cat driver.out" > "$E/build.log" 2>&1
cat "$E/build.log"

echo "== manifest.post (after build)"
python3 -I tools/verify_sources.py manifest "$SCR/pre" > "$E/manifest.post" || { echo "manifest.post failed"; exit 1; }
python3 -I tools/verify_sources.py record --repo . --id "$ID" --pre "$E/manifest.pre" --mid "$E/manifest.mid" --post "$E/manifest.post" \
  --command 'gfortran -O2 -c constants.f90' --command 'gfortran -O2 -c port-90.f90' --command 'gfortran -O2 -c bessel.f90' \
  --command 'gfortran -O2 -c feigen.f90' --command 'gfortran -O2 -c Blanch_Complex.f90' \
  --command 'gfortran -O2 -I../Src ../Src/*.o Driver.f90 -o driver' > "$E/record.log" 2>&1; echo "record_exit=$?"

echo "== VALUE lines: first 'is (re,im)' line of Driver's output (the angular block; RES prints the same format)"
python3 -I - "$E/build.log" <<'PY' | tee "$E/values.txt"
import re, sys
text = open(sys.argv[1]).read()
m = re.search(r"^\s*is\s+\(\s*([-+0-9.EeDd]+)\s*,\s*([-+0-9.EeDd]+)\s*\)", text, re.M)
if not m:
    sys.exit("no complex 'is' value found")
re_, im_ = (x.replace("D", "E").replace("d", "e") for x in m.groups())
print("VALUE angular_re", float(re_))
print("VALUE angular_im", float(im_))
PY
