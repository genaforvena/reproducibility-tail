#!/usr/bin/env bash
set -euo pipefail

ID=svdpack-lans1-belladi-ritz1
HERE="$(cd "$(dirname "$0")" && pwd)"

# Netlib source, sample input and reference are fetched only in the fetch-enabled sandbox.
cat "$HERE/impl/conda-explicit.txt" | tools/sandbox.sh --fetch "$ID" -- sh -c '
  set -e
  rm -rf /work/bin /work/env /work/mamba /work/.cache /work/.conda /work/.mamba
  rm -f /work/las1 /work/lai5 /work/lai7 /work/lao9 /work/env.explicit
  mkdir -p /work/bin
  curl -fsSL https://micro.mamba.pm/api/micromamba/linux-64/latest | tar -xj -C /work/bin --strip-components=1 bin/micromamba
  printf "%s  %s\n" 701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd /work/bin/micromamba | sha256sum -c -
  /work/bin/micromamba --version
  curl -fsSL -o /work/las1 https://netlib.org/svdpack/las1
  curl -fsSL -o /work/lai5 https://netlib.org/svdpack/lai5
  curl -fsSL -o /work/lai7 https://netlib.org/svdpack/lai7
  curl -fsSL -o /work/lao9 https://netlib.org/svdpack/lao9
  printf "%s  %s\n" \
    de86d9db55e39052f34b304c2d0d8f9724652626e083c44f702162a2082cde8c /work/las1 \
    6a5533a0feea9b4b721ba79e6f3070983e9e2d7e2fd2c78b34653ea3658ffd3e /work/lai5 \
    3b0f15c61995c20b3586abd89c4200e5cf5fcbf63580e8dcffec0a9c71beed2e /work/lai7 \
    f255588b505c451f525afb111a0bf5fe67935b812ab954b79a164de6a1dea21c /work/lao9 | sha256sum -c -
  cat > /work/env.explicit
  MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -p /work/env --file /work/env.explicit
'

# The old source passes a scalar to GNU ETIME, which current gfortran rejects.
# This changes only the timer helper's argument from TMP(1) to its declared array TMP.
tools/sandbox.sh "$ID" -- sh -c '
  set -e
  cp /work/lai5 /work/LAI5
  cp /work/lai7 /work/LAI7
  sed "s/TIMER=ETIME(TMP(1))/TIMER=ETIME(TMP)/" /work/las1 > /work/las1-patched.f
  export PATH=/work/bin:/work/env/bin:$PATH
  /work/env/bin/x86_64-conda-linux-gnu-gfortran -std=legacy -ffixed-line-length-none \
    -o /work/las1.exe /work/las1-patched.f
  for pass in 1 2; do
    rm -f /work/LAO8 /work/LAO9
    cd /work
    ./las1.exe < /work/LAI5 > "/work/pass${pass}.stdout" 2>&1
    cp /work/LAO9 "/work/pass${pass}.lao9"
  done
  value1=$(awk "/COMPUTED RITZ VALUES/{found=1; next} found && \$2 == \"1\" {print \$3; exit}" /work/pass1.lao9)
  value2=$(awk "/COMPUTED RITZ VALUES/{found=1; next} found && \$2 == \"1\" {print \$3; exit}" /work/pass2.lao9)
  test -n "$value1" && test "$value1" = "$value2"
  printf "two runs agree: %s\n" "$value1"
  printf "VALUE belladi_las1_ritz1 %s\n" "$value2"
'
