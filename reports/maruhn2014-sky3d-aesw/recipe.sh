#!/usr/bin/env bash
# Sky3D v1.0 static O16 run at the registered SkI3, 0.5 fm grid conditions.
# All author code is built and run only through tools/sandbox.sh.
set -euo pipefail
ID=maruhn2014-sky3d-aesw
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
URL=https://github.com/manybody/sky3d.git
COMMIT=c938132895491bc1e40bb480b1e25601689f01aa

tools/sandbox.sh --fetch "$ID" -- bash -c "set -euo pipefail
  mkdir -p /work/bin
  curl -fsSL https://micro.mamba.pm/api/micromamba/linux-64/latest | tar -xj -C /work/bin --strip-components=1 bin/micromamba
  MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/env -c conda-forge 'gfortran_linux-64=16.2.0' 'fftw=3.3.11' 'lapack=3.11.0' 'make=4.4.1'
  git clone --depth 1 --branch v1.0 '$URL' /work/sky3d
  test \"\$(git -C /work/sky3d rev-parse HEAD)\" = '$COMMIT'
  ln -s /work/env/bin/x86_64-conda-linux-gnu-gfortran /work/bin/gfortran
  cd /work/sky3d
  PATH=/work/bin:/work/env/bin:\$PATH LD_LIBRARY_PATH=/work/env/lib make -C Code
" 

tools/sandbox.sh "$ID" -- bash -c 'set -euo pipefail
  cd /work/sky3d/Test/Static
  cp for005.static for005
  sed -i "s/name=\x27SV-bas\x27/name=\x27SkI3\x27/; s/nx=24,ny=24,nz=24,dx=1.0,dy=1.0,dz=1.0,/nx=48,ny=48,nz=48,dx=0.5,dy=0.5,dz=0.5,/" for005
  PATH=/work/bin:/work/env/bin:$PATH LD_LIBRARY_PATH=/work/env/lib ../../Code/sky3d.seq < for005 > /work/registered.stdout 2> /work/registered.stderr
  awk '\''$1=="Total" && $2=="energy:" {v=$3} END {if (v=="") exit 1; print "VALUE 16O binding energy at 0.5 fm grid spacing " v}'\'' /work/registered.stdout
'
