#!/usr/bin/env bash
# Rebuild and compare the STSWM T42 Test Case 2 five-day normalized height L2 error.
set -euo pipefail
ID=drake1993-stswm-test2-t42-height-error
URL=https://www.netlib.org/chammp/stswm.tgz
SHA=385b001d0b116f86026e8df9f8c27f7749ed0533231c8b42541b1b8e2af2d9f1
MAMBA_SHA=9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
W=/mnt/mishe-scratch/reproducibility-tail/$ID
E="$root/reports/$ID/evidence"
mkdir -p "$E" "$W"
cp "$E/micromamba-2.10.0.tar.bz2" "$W/micromamba.tar.bz2"
cd "$root"

# Fetch only public artifacts and install the pinned Fortran compiler inside the sandbox.
tools/sandbox.sh --fetch "$ID" -- bash -c "set -e; rm -rf /work/pre /work/build /work/gfortran-env /work/bin; mkdir -p /work/pre /work/bin; curl -fsSL '$URL' -o /work/stswm.tgz; echo '$SHA  /work/stswm.tgz' | sha256sum -c -; tar -xzf /work/stswm.tgz -C /work/pre; echo '$MAMBA_SHA  /work/micromamba.tar.bz2' | sha256sum -c -; tar -xjf /work/micromamba.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; /work/bin/micromamba create -y -p /work/gfortran-env -c conda-forge gfortran_linux-64=16.2.0=hf502a2e_4"

# G2 manifest 1: the archive's sources immediately after extraction, before a build workaround.
python3 -I tools/verify_sources.py manifest "$W/pre" > "$W/manifest.pre"

# G1: try the authors' documented make route without compiler aliases or compatibility flags.
tools/sandbox.sh "$ID" -- bash -c "cd /work/pre/src && make" > "$E/original-attempt.log" 2>&1 || true

# Prepare a separate build copy. The workaround supplies compiler flags and the archive's dummy libraries.
tools/sandbox.sh "$ID" -- cp -a /work/pre /work/build
python3 -I tools/verify_sources.py manifest "$W/build" > "$W/manifest.mid"

# These are the exact documented make invocation plus compiler compatibility flags. No source is edited here.
tools/sandbox.sh "$ID" -- bash -c 'export PATH=/work/gfortran-env/bin:/work/bin:/usr/bin:/bin; cd /work/build/src; make MACHINE=sun SUNFC=/work/gfortran-env/bin/x86_64-conda-linux-gnu-gfortran SUNLDR=/work/gfortran-env/bin/x86_64-conda-linux-gnu-gfortran SUNFFLAGS="-O2 -fdefault-real-8 -fno-range-check -std=legacy -ffixed-line-length-none -fallow-argument-mismatch" GRAPHICS=ncarg.o NETCDF=netcdf.o CDFINC=/work/build/src/netcdf.inc D01AHE=adquad.o FFT=fft99f.o; cp stswm /work/stswm-o2'
tools/sandbox.sh "$ID" -- bash -c 'export PATH=/work/gfortran-env/bin:/work/bin:/usr/bin:/bin; cd /work/build/src; rm -f *.o stswm; make MACHINE=sun SUNFC=/work/gfortran-env/bin/x86_64-conda-linux-gnu-gfortran SUNLDR=/work/gfortran-env/bin/x86_64-conda-linux-gnu-gfortran SUNFFLAGS="-O2 -fno-align-commons -fdefault-real-8 -fno-range-check -std=legacy -ffixed-line-length-none -fallow-argument-mismatch" GRAPHICS=ncarg.o NETCDF=netcdf.o CDFINC=/work/build/src/netcdf.inc D01AHE=adquad.o FFT=fft99f.o; cp stswm /work/stswm-o2-fno-align'
# G2 manifest 3: after the authors' build tools have run.
python3 -I tools/verify_sources.py manifest "$W/build" > "$W/manifest.post"

python3 -I tools/verify_sources.py record --repo "$root" --id "$ID" --pre "$W/manifest.pre" --mid "$W/manifest.mid" --post "$W/manifest.post" \
  --command 'make MACHINE=sun SUNFC=/work/gfortran-env/bin/x86_64-conda-linux-gnu-gfortran SUNLDR=/work/gfortran-env/bin/x86_64-conda-linux-gnu-gfortran SUNFFLAGS="-O2 -fdefault-real-8 -fno-range-check -std=legacy -ffixed-line-length-none -fallow-argument-mismatch" GRAPHICS=ncarg.o NETCDF=netcdf.o CDFINC=/work/build/src/netcdf.inc D01AHE=adquad.o FFT=fft99f.o' \
  --command 'make MACHINE=sun SUNFC=/work/gfortran-env/bin/x86_64-conda-linux-gnu-gfortran SUNLDR=/work/gfortran-env/bin/x86_64-conda-linux-gnu-gfortran SUNFFLAGS="-O2 -fno-align-commons -fdefault-real-8 -fno-range-check -std=legacy -ffixed-line-length-none -fallow-argument-mismatch" GRAPHICS=ncarg.o NETCDF=netcdf.o CDFINC=/work/build/src/netcdf.inc D01AHE=adquad.o FFT=fft99f.o'

# Run both binaries against the documented 120-hour duration and retain full logs.
for variant in o2 o2-fno-align; do
  bin="/work/stswm-$variant"
  tools/sandbox.sh "$ID" -- bash -c "cd /work/build/test2; awk '/TAUE[[:space:]]*=/ { sub(/TAUE[[:space:]]*=.*/, \"TAUE = 120.0,\"); } { print }' exp.0002 | '$bin' > '/work/stdout-$variant' 2> '/work/stderr-$variant'"
  tools/sandbox.sh "$ID" -- cat "/work/stdout-$variant" > "$E/pass-$variant.stdout"
  tools/sandbox.sh "$ID" -- cat "/work/stderr-$variant" > "$E/pass-$variant.stderr"
  value="$(awk '/NSTEP = *480, TAU = *120.00 HRS/{getline; getline; for(i=1;i<=NF;i++) if($i=="L2") {gsub(",", "", $(i+2)); print $(i+2); exit}}' "$E/pass-$variant.stdout")"
  echo "VALUE T42_case2_normalized_l2_height_error $value"
done
