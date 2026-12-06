#!/usr/bin/env bash
set -euo pipefail

ID=touhami2012-specdicho-projection-idempotence
HERE="$(cd "$(dirname "$0")" && pwd)"

# Fetch and pin the authors' CALGO 918 artifact and the sandbox-local Octave toolchain.
cat "$HERE/impl/octave-explicit.txt" | tools/sandbox.sh --fetch "$ID" -- bash -c '
  set -euo pipefail
  rm -rf /work/bin /work/octave-env /work/mamba /work/.cache /work/.conda
  rm -f /work/918.zip /work/octave-explicit.txt
  mkdir -p /work/bin
  curl --retry 5 --retry-all-errors --retry-delay 2 -fsSL https://micro.mamba.pm/api/micromamba/linux-64/latest | tar -xj -C /work/bin --strip-components=1 bin/micromamba
  printf "%s  %s\n" 701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd /work/bin/micromamba | sha256sum -c -
  curl -fsSL -o /work/918.zip https://netlib.org/toms/918.zip
  printf "%s  %s\n" 2305cdd39cd87561618e5556a4a570c6be00a68be6231d83a130648775019596 /work/918.zip | sha256sum -c -
  unzip -oq /work/918.zip -d /work
  cat > /work/octave-explicit.txt
  MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -p /work/octave-env --file /work/octave-explicit.txt
  rm -rf /work/mamba/pkgs
  /work/bin/micromamba run -p /work/octave-env octave --version
'

# Run the unmodified authors' driver twice, then repeat with a distinct BLAS thread
# setting. The driver pauses interactively, so newline input advances its prompts.
tools/sandbox.sh "$ID" -- bash -c '
  set -euo pipefail
  cd /work/918/Matlab
  run_driver() {
    log="$1"
    shift
    printf "\n%.0s" {1..40} | OCTAVE_PATH=/work/918/Matlab/Src "$@" octave --no-gui --quiet Drivers/testspecdicho.m > "$log" 2>&1
    awk "/NORM\\(H\\)/ {print \$8; exit}" "$log"
  }
  value1=$(run_driver /work/pass1.log /work/bin/micromamba run -p /work/octave-env)
  value2=$(run_driver /work/pass2.log /work/bin/micromamba run -p /work/octave-env)
  value_alt=$(OPENBLAS_NUM_THREADS=1 run_driver /work/alternate.log /work/bin/micromamba run -p /work/octave-env)
  test -n "$value1" && test "$value1" = "$value2" && test "$value2" = "$value_alt"
  printf "two default runs agree: %s\n" "$value2"
  printf "alternate thread setting agrees: %s\n" "$value_alt"
  printf "VALUE Frank matrix spectral projection idempotence error %s\n" "$value2"
'
