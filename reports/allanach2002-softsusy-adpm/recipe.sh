#!/usr/bin/env bash
# Rebuild SOFTSUSY3.2.2 and rerun its shipped smoke test; the point-II claim is blocked.
set -euo pipefail
ID=allanach2002-softsusy-adpm
SHA=bcbdecc79667589835f615f534ca9a031902a436765f72c13ff0800288c2a6ee
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E"
cd "$root"

# Fetch only published code and the compiler dependency, inside fetch mode.
tools/sandbox.sh --fetch "$ID" -- bash -lc 'set -euo pipefail
mkdir -p /work/bin /work/source
curl -fLsS -o /work/adpm_v3_0.tar.gz https://data.mendeley.com/public-files/datasets/x5f95fvkfc/files/43d9d073-4644-4c0a-838f-d4296a7d1f00/file_downloaded
echo "bcbdecc79667589835f615f534ca9a031902a436765f72c13ff0800288c2a6ee  /work/adpm_v3_0.tar.gz" | sha256sum -c -
tar -xzf /work/adpm_v3_0.tar.gz -C /work/source
curl -fLsS https://micro.mamba.pm/api/micromamba/linux-64/2.10.0 | tar -xj -C /work/bin --strip-components=1 bin/micromamba
test "$(/work/bin/micromamba --version)" = 2.10.0
MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/gfortran-env -c conda-forge "gfortran_linux-64=16.2.0"'

# Keep linker shims outside the unpacked sources. The sandbox exposes /usr/lib64
# while this host's linkable glibc files live in /usr/lib/x86_64-linux-gnu.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail
printf "GROUP (/usr/lib/x86_64-linux-gnu/libm.so.6 /usr/lib/x86_64-linux-gnu/libmvec.so.1)\n" > /work/libm.so
printf "GROUP (/usr/lib/x86_64-linux-gnu/libc.so.6 /usr/lib/x86_64-linux-gnu/libc_nonshared.a AS_NEEDED (/usr/lib/x86_64-linux-gnu/ld-linux-x86-64.so.2))\n" > /work/libc.so
cd /work/source/softsusy-3.2.2
CXXFLAGS="-O2 -L/work" ./configure F77=/work/gfortran-env/bin/x86_64-conda-linux-gnu-gfortran
LD_LIBRARY_PATH=/work/source/softsusy-3.2.2/.libs make
LD_LIBRARY_PATH=/work/source/softsusy-3.2.2/.libs ./softsusy.x > /work/softsusy-smoke.out
tar -xzf /work/adpm_v3_0.tar.gz -O softsusy-3.2.2/outputTest > /work/outputTest.ref
diff -u /work/outputTest.ref /work/softsusy-smoke.out || true
sha256sum /work/softsusy-smoke.out' > "$E/recipe-smoke.log" 2>&1
cp "$SCRATCH/softsusy-smoke.out" "$E/softsusy-smoke-2026-12-02.txt"
cat "$E/recipe-smoke.log"
