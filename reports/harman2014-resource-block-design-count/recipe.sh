#!/usr/bin/env bash
set -euo pipefail
ID=harman2014-resource-block-design-count
HERE=$(cd "$(dirname "$0")" && pwd)

# Fetch only the registered authors' files and a versioned, hash-pinned
# micromamba bootstrap. Paper code runs only in the network-isolated step below.
tools/sandbox.sh --fetch "$ID" -- bash -lc '
  set -euo pipefail
  mkdir -p /work/bin
  curl -fLsS https://micro.mamba.pm/api/micromamba/linux-64/2.10.0 | tar -xj -C /work bin/micromamba
  echo "701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd  /work/bin/micromamba" | sha256sum -c -
  curl -fSLo /work/Example1b.m https://www.iam.fmph.uniba.sk/design/Example1b.m
  curl -fSLo /work/Hugo.m https://www.iam.fmph.uniba.sk/design/Hugo.m
  echo "72f9764dff501c431f22da840169520689b0e3db03bfa8136f4b2923010fc0f4  /work/Example1b.m" | sha256sum -c -
  echo "0b5a24a38954b73fabf3f53de30d68a809abe570dd7f711d4947384639a5de85  /work/Hugo.m" | sha256sum -c -
'

cat "$HERE/evidence/environment-linux-64.lock" | tools/sandbox.sh "$ID" -- sh -c 'cat > /work/environment-linux-64.lock'

# The explicit conda-forge lock fixes all package URLs and builds.
tools/sandbox.sh --fetch "$ID" -- bash -lc '
  set -euo pipefail
  /work/bin/micromamba create -y -p /work/octave-env -f /work/environment-linux-64.lock
'

# This is the authors' unmodified Example1b -> Hugo call. The fixed registered
# seed and search limit are applied before calling the paper's implementation.
SANDBOX_WALL_SECONDS=240 tools/sandbox.sh "$ID" -- bash -lc '
  set -euo pipefail
  /work/bin/micromamba run -p /work/octave-env octave --no-gui --quiet --eval \
    "addpath(genpath(\"/work/octave-env/share/octave/packages/statistics-1.8.2\")); rng(20261205, \"twister\"); [phi,w]=Example1b(120); fprintf(\"VALUE block_count %.0f\\n\", sum(w));"
'
