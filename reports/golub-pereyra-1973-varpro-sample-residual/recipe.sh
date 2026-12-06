#!/usr/bin/env bash
# Rebuild and rerun the Netlib VARPRO sample from the authors' source and driver.
# Claim: the final sample residual norm is 0.007392493 (tol_abs 5e-10).
set -euo pipefail
ID=golub-pereyra-1973-varpro-sample-residual
URL=https://www.netlib.org/opt
SHA_VARPRO=54bb4219ddbb43e6a418533c118700a0e790de7a24878b8b8bd5d17f54cb4313
SHA_DRV=07137f2148010e5ea2307700c29c4022a8e3b709a63e678175b1ece18bd21b66
SHA_INPUT=ef663ad91840dc1326ac23bcf128bebbcba3d4021b1c05cc58dc9aea89886e31
SHA_REF=929f5bf790a98a67c53bf79788a76bf032433868e758a82e09aba3afd7099e2b
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
E="$root/reports/$ID/evidence"
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E/reference"
cd "$root"
exec > >(tee "$LOG") 2>&1
G=/work/fortran/bin/x86_64-conda-linux-gnu-gfortran

echo "== fetch Netlib files and pinned build toolchain inside sandbox"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; cd /work; rm -rf src build1 build2 build-o0 build-static; mkdir -p src; cd src
  curl -fsSL '$URL/varpro' -o varpro
  curl -fsSL '$URL/varpro-drv' -o varpro-drv
  curl -fsSL '$URL/varpro-input' -o varpro-input
  curl -fsSL '$URL/varpro-output' -o varpro-output
  printf '%s  %s\n' '$SHA_VARPRO' varpro '$SHA_DRV' varpro-drv '$SHA_INPUT' varpro-input '$SHA_REF' varpro-output | sha256sum -c -
  cd /work; curl -fsSL -o mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest
  mkdir -p bin; tar -xjf mm.tar.bz2 -C bin --strip-components=1 bin/micromamba
  MAMBA_ROOT_PREFIX=/work/mamba ./bin/micromamba create -y -q -p /work/fortran -c conda-forge gfortran_linux-64
  /work/fortran/bin/x86_64-conda-linux-gnu-gfortran --version | head -1" > "$E/fetch.log" 2>&1 || { echo "FETCH-FAILED"; tail -30 "$E/fetch.log"; exit 1; }
cat "$E/fetch.log"
tools/sandbox.sh "$ID" -- cat /work/src/varpro-output > "$E/reference/varpro-output"
sha256sum "$E/reference/varpro-output" > "$E/reference/varpro-output.sha256"
tools/sandbox.sh "$ID" -- sh -c 'cd /work/src && ln -s varpro varpro.f && ln -s varpro-drv varpro-drv.f'

echo "== manifest.pre immediately after the registered source files are fetched"
python3 -I tools/verify_sources.py manifest "$SCR/src" > "$E/manifest.pre"
echo "== G1, authors' files with the default automatic-storage behavior"
tools/sandbox.sh "$ID" -- sh -c "set -e; cd /work; export PATH=/work/fortran/bin:\$PATH; mkdir -p build-original; cd build-original; \
  $G -O2 -std=legacy -x f77 ../src/varpro.f ../src/varpro-drv.f -o varpro; \
  ./varpro < ../src/varpro-input > run.out; cp run.out /work/run-original.out" > "$E/original-attempt.log" 2>&1 || true
tools/sandbox.sh "$ID" -- cat /work/run-original.out > "$E/run-original.txt" || true

echo "== build-only workaround: the authors' source needs static local storage (-fno-automatic) with this compiler"
echo "== manifest.mid after selecting compiler flags and immediately before builds"
python3 -I tools/verify_sources.py manifest "$SCR/src" > "$E/manifest.mid"
tools/sandbox.sh "$ID" -- sh -c 'set -e; cd /work; export PATH=/work/fortran/bin:$PATH; mkdir -p build1 build2; \
  cd build1; x86_64-conda-linux-gnu-gfortran -O2 -std=legacy -fno-automatic -x f77 ../src/varpro.f ../src/varpro-drv.f -o varpro; ./varpro < ../src/varpro-input > run.out; cp run.out /work/run-pass1.out; \
  cd /work/build2; x86_64-conda-linux-gnu-gfortran -O2 -std=legacy -fno-automatic -x f77 ../src/varpro.f ../src/varpro-drv.f -o varpro; ./varpro < ../src/varpro-input > run.out; cp run.out /work/run-pass2.out'
echo "== manifest.post after both clean builds and runs"
python3 -I tools/verify_sources.py manifest "$SCR/src" > "$E/manifest.post"
python3 -I tools/verify_sources.py record --repo . --id "$ID" --pre "$E/manifest.pre" --mid "$E/manifest.mid" --post "$E/manifest.post" \
  --command 'x86_64-conda-linux-gnu-gfortran -O2 -std=legacy -fno-automatic -x f77 ../src/varpro.f ../src/varpro-drv.f -o varpro' \
  --command 'x86_64-conda-linux-gnu-gfortran -O2 -std=legacy -fno-automatic -x f77 ../src/varpro.f ../src/varpro-drv.f -o varpro' > "$E/source-record.log"
cat "$E/source-record.log"

tools/sandbox.sh "$ID" -- cat /work/run-pass1.out > "$E/run-pass1.txt"
tools/sandbox.sh "$ID" -- cat /work/run-pass2.out > "$E/run-pass2.txt"
extract_value() {
  awk '/NORM OF RESIDUAL =/ {v=$0; sub(/^.*NORM OF RESIDUAL = */,"",v); sub(/[[:space:]].*$/, "", v)} END {if (v=="") exit 1; printf "%.12g\n", v+0}' "$1"
}
v1="$(extract_value "$E/run-pass1.txt")"
v2="$(extract_value "$E/run-pass2.txt")"
printf 'VALUE VARPRO sample final residual norm %s\n' "$v1" | tee "$E/values-run1.txt"
printf 'VALUE VARPRO sample final residual norm %s\n' "$v2" | tee "$E/values-run2.txt"
test "$v1" = "$v2"
echo "clean pass values agree"
