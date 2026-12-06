#!/usr/bin/env bash
# Rebuild and rerun the authors' LYAPACK 1.0 demo_l1 for the registered normalized residual.
# The only patch is impl/flops.m: the obsolete operation-count API is diagnostic only.
set -euo pipefail
ID=penzl1999-lyapack-lrcf-adi-residual
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCR="/mnt/mishe-scratch/reproducibility-tail/$ID"
mkdir -p "$SCR"
cp "$here/impl/flops.m" "$SCR/flops.m"
cp "$E/environment-octave84.explicit" "$SCR/environment-octave84.explicit"

echo '== fetch pinned Netlib archive and Octave 8.4.0 environment'
tools/sandbox.sh --fetch "$ID" -- bash -c '
  set -euo pipefail
  curl -fLs https://micro.mamba.pm/api/micromamba/linux-64/latest -o /work/micromamba.tar.bz2
  tar -xjf /work/micromamba.tar.bz2 -C /work bin/micromamba
  echo "701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd  /work/bin/micromamba" | sha256sum -c -
  MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/octave8 -f /work/environment-octave84.explicit
  curl -fLs https://www.netlib.org/lyapack/lyapack.tar.gz -o /work/lyapack.tar.gz
  echo "ecedbb81fadfc68475659df9a4b18c64f8635d11d6fb0f56a288d49aef44eca4  /work/lyapack.tar.gz" | sha256sum -c -
'

echo '== run demo_l1 with the no-op flop diagnostic shim; no network'
tools/sandbox.sh "$ID" -- bash -c '
  set -euo pipefail
  tar -xzf /work/lyapack.tar.gz -C /work
  MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba run -p /work/octave8 octave --no-gui --quiet --eval "addpath(\"/work\"); addpath(genpath(\"/work/lyapack\")); cd(\"/work/lyapack/demos\"); demo_l1; fprintf(\"VALUE Normalized Lyapunov residual norm in demo_l1 %.17g\\n\", normal_res_norm)"
'
