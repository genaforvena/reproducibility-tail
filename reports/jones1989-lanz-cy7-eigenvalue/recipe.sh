#!/usr/bin/env bash
# Rebuild the registered LANZ CY7 test using the two pinned Netlib archives.
# The available GNU Fortran compatibility attempts stop before an executable
# is produced; this recipe preserves that result rather than emitting a value.
set -euo pipefail
ID=jones1989-lanz-cy7-eigenvalue
URL1=https://netlib.org/lanz/lanz_file1.tgz
URL2=https://netlib.org/lanz/lanz_file2.tgz
SHA1=6f022d2a181a025f98596104531f087384612b6d8d70b3c2c523989589cacf56
SHA2=d5e7381c424c772b0ad88aa186d6bf112bb183dcc7825d881f27c92272158bac
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E"
LOG="${LOG:-$E/recipe-run.log}"
cd "$root"
exec > >(tee "$LOG") 2>&1
rm -rf "$SCR"

echo '== fetch and verify the two registered archives'
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; curl -fsSL -o /work/lanz_file1.tgz '$URL1'; curl -fsSL -o /work/lanz_file2.tgz '$URL2'; echo '$SHA1  /work/lanz_file1.tgz' | sha256sum -c; echo '$SHA2  /work/lanz_file2.tgz' | sha256sum -c"
cp "$SCR/lanz_file1.tgz" "$E/lanz_file1.tgz"
cp "$SCR/lanz_file2.tgz" "$E/lanz_file2.tgz"

echo "== unpack both parts into the authors' documented tree"
tools/sandbox.sh "$ID" -- sh -c 'set -e; mkdir -p /work/a /work/b /work/src; tar -xzf /work/lanz_file1.tgz -C /work/a; tar -xzf /work/lanz_file2.tgz -C /work/b; cp -a /work/a/lanz_file1/lanz_src/. /work/src/; cp -a /work/b/lanz_file2/lanz_src/. /work/src/; cp /work/src/matrices/out1 /work/out1; cp /work/src/matrices/input.test1 /work/input.test1'
cp "$SCR/out1" "$E/out1"
cp "$SCR/input.test1" "$E/input.test1"
sha256sum "$E/out1"

echo '== G1 documented target build with unmodified sources'
if tools/sandbox.sh "$ID" -- sh -c 'cd /work/src && make sun4' > "$E/original-attempt-build.log" 2>&1; then
  echo 'unexpected: build succeeded without a Fortran compiler'
else
  echo "documented build failed with exit $?"
  tail -20 "$E/original-attempt-build.log"
fi

echo '== install sandbox GNU Fortran and retry with the historical f77 alias'
tools/sandbox.sh --fetch "$ID" -- sh -c 'set -e; mkdir -p /work/bin; test -x /work/bin/micromamba || { curl -fsSL https://micro.mamba.pm/api/micromamba/linux-64/latest | tar -xj -C /work bin/micromamba; }; test -x /work/env/bin/gfortran || /work/bin/micromamba create -y -q -p /work/env -c conda-forge gfortran make; /work/env/bin/gfortran --version | head -1 > /work/gfortran-version.txt'
cp "$SCR/gfortran-version.txt" "$E/gfortran-version.txt"
if tools/sandbox.sh "$ID" -- sh -c 'set -e; ln -sf /work/env/bin/gfortran /work/bin/f77; export PATH=/work/bin:/work/env/bin:/usr/bin:/bin; cd /work/src; make sun4' > "$E/gnu-build-with-f77.log" 2>&1; then
  echo 'unexpected: build succeeded with the f77 alias'
else
  echo "GNU Fortran build failed with exit $?"
  tail -25 "$E/gnu-build-with-f77.log"
fi

echo '== retry with legacy and intrinsic compiler flags'
if tools/sandbox.sh "$ID" -- sh -c 'set -e; export PATH=/work/bin:/work/env/bin:/usr/bin:/bin; cd /work/src; make sun4 FFLAGS="-w -O -fall-intrinsics -std=legacy"' > "$E/gnu-build-legacy-flags.log" 2>&1; then
  echo 'unexpected: build succeeded with compatibility flags'
else
  echo "GNU Fortran compatibility build failed with exit $?"
  tail -25 "$E/gnu-build-legacy-flags.log"
fi

echo 'BLOCKED: no LANZ test executable was built, so no claimed eigenvalue was produced.'
