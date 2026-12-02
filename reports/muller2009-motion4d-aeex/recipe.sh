#!/usr/bin/env bash
set -euo pipefail
ID=muller2009-motion4d-aeex
URL=https://codeload.github.com/tauzero7/Motion4D/tar.gz/77c9b0787ef9bfeffbba144e57e6c2a45e2c99c7
SHA=24243aff89afbf87889d9a113c83cf4dc2fa8d226d64b5cdcbd61fe9091c2f6d
MM_SHA=9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
root="$(cd "$(dirname "$0")/../.." && pwd)"
E="$root/reports/$ID/evidence"
cd "$root"
mkdir -p "$E"
exec > >(tee "$E/recipe-run.log") 2>&1

# Stage the pinned installer and explicit GSL environment into the sandbox scratch.
cat "$E/micromamba.tar.bz2" | tools/sandbox.sh "$ID" -- sh -c 'cat > /work/micromamba.tar.bz2'
cat "$E/environment.explicit.txt" | tools/sandbox.sh "$ID" -- sh -c 'cat > /work/environment.explicit'

echo '== fetch pinned source and install pinned GSL packages inside the fetch sandbox'
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; rm -rf /work/source /work/build /work/env /work/mamba /work/bin /work/.cache /work/.mamba; mkdir -p /work/source /work/bin; echo '$MM_SHA  /work/micromamba.tar.bz2' | sha256sum -c -; tar -xjf /work/micromamba.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; /work/bin/micromamba --version; curl -fsSL -o /work/source.tar.gz '$URL'; echo '$SHA  /work/source.tar.gz' | sha256sum -c -; tar -xzf /work/source.tar.gz --strip-components=1 -C /work/source; MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/env --file /work/environment.explicit; /work/bin/micromamba list -p /work/env"

echo '== original documented CMake build of m4dTestCircular with C++11'
tools/sandbox.sh "$ID" -- sh -c 'set -e; export LD_LIBRARY_PATH=/work/env/lib:/work/source/lib; cmake -S /work/source -B /work/build -DCOMPILE_TEST_PRGS=ON -DCOMPILE_ALL_METRICS=ON -DCMAKE_CXX_FLAGS=-std=c++11 -DGSL_DIR=/work/env -DGSL_LIB_DIR=/work/env/lib; cmake --build /work/build --target m4dTestCircular -j2'

echo '== two documented driver passes; its source intentionally returns status 1 after printing the result'
tools/sandbox.sh "$ID" -- sh -c 'set -u; export LD_LIBRARY_PATH=/work/env/lib:/work/source/lib; cd /work/source/test/testCircular; for pass in 1 2; do rc=0; ./m4dTestCircular 6 > "/work/points-$pass.dat" 2> "/work/run-$pass.stderr" || rc=$?; test "$rc" -eq 1 || { echo "unexpected driver exit $rc"; exit 1; }; value=$(sed -n "s/^Geodesic precession of e_1 after one orbit: \\([0-9.]*\\) deg\\.$/\\1/p" "/work/run-$pass.stderr"); test -n "$value" || { echo "missing precession line on pass $pass"; exit 1; }; hash=$(sha256sum "/work/points-$pass.dat" | cut -d" " -f1); echo "pass=$pass driver_exit=$rc points_sha256=$hash value=$value"; echo "VALUE precession $value"; done; cmp /work/points-1.dat /work/points-2.dat'
