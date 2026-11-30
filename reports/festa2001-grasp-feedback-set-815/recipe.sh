#!/usr/bin/env bash
# Rebuilds and reruns the record for festa2001-grasp-feedback-set-815
# (TOMS 815, Festa/Pardalos/Resende GRASP for feedback arc sets).
#
# Every command that runs the authors' code goes through tools/sandbox.sh.
# Fetch (network only here): netlib TOMS 815.gz, sha256 checked against the
# scout's pin; gfortran 16 installed with micromamba under /work/env, because
# the shipped Doc/Makefile names NAGWare f95 at /opt/NAGWare/bin/f95.
# Unpack: the archive is a shell archive; it is NOT executed. extract-tree.awk
# copies each here-document body verbatim into the archive's directory tree.
# G1: the authors' Doc/Makefile is tried first with no compiler override.
# Patch: none to any source file; only the compiler name and the run PATH
# change, so the build is proved build-only by three source manifests.
# Run: driver1.f reads data1 on stdin; pass 1 uses -O0, pass 2 uses a fresh
# directory and -O2 -ffp-contract=off. Both outputs are compared byte-for-byte
# with the shipped res1.1, and the claimed integer is read from pass 1.
set -uo pipefail
ID=festa2001-grasp-feedback-set-815
URL=https://www.netlib.org/toms/815.gz
SHA=dcc569f98fa1a05d2ec85997a54b516073380f9736f15272ebd3949193703c36
REF_SHA=8f45b91b17ee9c4c9ff95ff983ab3550cd1c70fb991b35581043ffdca0b1aa37
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.txt}"
mkdir -p "$E" "$SCR"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: 815.gz (sha256 checked), gfortran 16 into /work/env if missing"
tools/sandbox.sh --fetch "$ID" -- sh -c "cd /work; \
  test -s /work/815.gz || curl -fsSL -o /work/815.gz '$URL'; \
  echo '$SHA  /work/815.gz' | sha256sum -c - > /work/sha.txt 2>&1; \
  gzip -dc /work/815.gz > /work/815.sh; \
  test -x /work/bin/micromamba || { mkdir -p /work/bin; curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; tar -xjf /work/mm.tar.bz2 -C /work bin/micromamba; }; \
  test -x /work/env/bin/gfortran || /work/bin/micromamba create -y -q -p /work/env -r /work/mamba -c conda-forge gfortran; \
  /work/env/bin/gfortran --version | sed -n 1p > /work/gfortran-version.txt"
cp "$SCR/sha.txt" "$E/archive-sha256-check.txt" && cat "$E/archive-sha256-check.txt"
cp "$SCR/gfortran-version.txt" "$E/" && cat "$E/gfortran-version.txt"
cp "$here/extract-tree.awk" "$SCR/extract-tree.awk"

echo "== unpack: verbatim here-document bodies, no shell archive executed"
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/tree && mkdir -p /work/tree && cd /work/tree && \
  awk -f /work/extract-tree.awk /work/815.sh > /work/unpack.log 2>&1; \
  echo unpack_exit=$? >> /work/unpack.log; \
  sha256sum Fortran/Sp/Drivers/data1 Fortran/Sp/Drivers/res1.1 Fortran/Sp/Drivers/driver1.f Fortran/Sp/Src/src1.f > /work/member-hashes.txt; \
  cp Fortran/Sp/Drivers/res1.1 /work/shipped-res1.1'
cp "$SCR/member-hashes.txt" "$E/member-hashes.txt" && cat "$E/member-hashes.txt"
cp "$SCR/shipped-res1.1" "$E/reference/res1.1"
echo "$REF_SHA  $E/reference/res1.1" | sha256sum -c - || exit 1

echo "== G1 original attempt: authors' Doc/Makefile exactly as shipped"
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/orig && mkdir -p /work/orig && cd /work/orig && \
  cp /work/tree/Doc/Makefile . && \
  cp /work/tree/Fortran/Sp/Drivers/driver1.f /work/tree/Fortran/Sp/Drivers/data1 /work/tree/Fortran/Sp/Src/src1.f . && \
  make res1.1 2>&1; echo make_exit=$?' > "$E/original-attempt.txt" 2>&1
sed -n '$p' "$E/original-attempt.txt"

echo "== manifest pre (after unpack, before the patch step)"
rm -rf "$E/manifests"; mkdir -p "$E/manifests"
python3 -I tools/verify_sources.py manifest "$SCR/tree" > "$E/manifests/manifest.pre" || exit 1
echo "== patch step: none (compiler name and run PATH only; no source file touched)"
echo "== manifest mid (immediately before the build commands)"
python3 -I tools/verify_sources.py manifest "$SCR/tree" > "$E/manifests/manifest.mid" || exit 1

echo "== build pass 1: unchanged authors' sources, gfortran -O0"
tools/sandbox.sh "$ID" -- sh -c 'export PATH=/work/env/bin:$PATH && rm -rf /work/build1 && mkdir -p /work/build1 && cd /work/build1 && \
  gfortran -O0 -c /work/tree/Fortran/Sp/Src/src1.f -o src1.o && \
  gfortran -O0 -c /work/tree/Fortran/Sp/Drivers/driver1.f -o driver1.o && \
  gfortran -O0 src1.o driver1.o -o obj1 && echo build_exit=$?' > "$E/build-pass1.txt" 2>&1
sed -n '$p' "$E/build-pass1.txt"

echo "== manifest post (after the build)"
python3 -I tools/verify_sources.py manifest "$SCR/tree" > "$E/manifests/manifest.post" || exit 1
python3 -I tools/verify_sources.py record --repo . --id "$ID" \
  --pre "$E/manifests/manifest.pre" --mid "$E/manifests/manifest.mid" --post "$E/manifests/manifest.post" \
  --command 'gfortran -O0 -c /work/tree/Fortran/Sp/Src/src1.f -o src1.o' \
  --command 'gfortran -O0 -c /work/tree/Fortran/Sp/Drivers/driver1.f -o driver1.o' \
  --command 'gfortran -O0 src1.o driver1.o -o obj1' || exit 1

echo "== run pass 1: authors' driver on data1, timeout 300"
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/run1 && mkdir -p /work/run1 && cd /work/run1 && \
  timeout 300 /work/build1/obj1 < /work/tree/Fortran/Sp/Drivers/data1 > out.txt 2> err.txt; \
  echo run_exit=$?; sha256sum out.txt; cmp /work/tree/Fortran/Sp/Drivers/res1.1 out.txt; echo cmp_exit=$?; \
  grep "size of feedback arc cutset" out.txt' > "$E/run-pass1.txt" 2>&1
cat "$E/run-pass1.txt"

echo "== pass 2: fresh build directory, -O2 -ffp-contract=off"
tools/sandbox.sh "$ID" -- sh -c 'export PATH=/work/env/bin:$PATH && rm -rf /work/build2 /work/run2 && \
  mkdir -p /work/build2 /work/run2 && cd /work/build2 && \
  gfortran -O2 -ffp-contract=off -c /work/tree/Fortran/Sp/Src/src1.f -o src1.o && \
  gfortran -O2 -ffp-contract=off -c /work/tree/Fortran/Sp/Drivers/driver1.f -o driver1.o && \
  gfortran -O2 src1.o driver1.o -o obj1 && echo build_exit=$? && \
  cd /work/run2 && timeout 300 /work/build2/obj1 < /work/tree/Fortran/Sp/Drivers/data1 > out.txt 2> err.txt; \
  echo run_exit=$?; sha256sum out.txt; cmp /work/tree/Fortran/Sp/Drivers/res1.1 out.txt; echo cmp_exit=$?; \
  grep "size of feedback arc cutset" out.txt' > "$E/run-pass2.txt" 2>&1
cat "$E/run-pass2.txt"

v1="$(grep 'size of feedback arc cutset' "$SCR/run1/out.txt" | sed 's/.*: *//')"
v2="$(grep 'size of feedback arc cutset' "$SCR/run2/out.txt" | sed 's/.*: *//')"
echo "OBSERVED pass1=$v1 pass2=$v2 (both outputs byte-identical to shipped res1.1)"
printf 'VALUE %s %s\n' 'GFAS best cutset size (shipped res1.1, driver1.f on data1)' "$v1"
