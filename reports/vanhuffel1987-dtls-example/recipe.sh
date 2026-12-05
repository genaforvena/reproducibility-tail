#!/usr/bin/env bash
# Rebuild and rerun Van Huffel's documented DTLS example in a bounded sandbox.
set -euo pipefail
ID=vanhuffel1987-dtls-example
URL=https://netlib.org/vanhuffel
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
cd "$root"
E="$here/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E"
rm -rf "$SCR"

echo '== fetch public Netlib files and pinned conda-forge toolchain (network only here)'
tools/sandbox.sh --fetch "$ID" -- sh -c 'set -eu; cd /work; mkdir -p bin; \
  curl -fsSL -o dtls-doc https://netlib.org/vanhuffel/dtls-doc; \
  curl -fsSL -o dtls.f https://netlib.org/vanhuffel/dtls.f; \
  for f in bidiag cancel damin housh init tr2; do curl -fsSL -o "$f.f" "https://netlib.org/vanhuffel/$f.f"; done; \
  curl -fsSL -o dsvdc.f https://netlib.org/linpack/dsvdc.f; curl -fsSL -o dqrdc.f https://netlib.org/linpack/dqrdc.f; \
  printf "%s  %s\\n" \
    d43d44dedea6a1615f1f2308b05637578785684fa819f5e65f7ad49a250cb722 dtls-doc \
    589ff99aadfcaf8d0e8ed1562dfa9701953f4abfe4d827d556ce484e2d08dd01 dtls.f \
    78f84b5a3c486903c6521f30795febd3657c25e995dff6cc1ed6094f0f135e89 bidiag.f \
    a94a0474def8130040b1ad05eb78b9c8f59ac3d65f532627799ad6d11817b5bd cancel.f \
    c2a7fae1ea290d2b9ba8f7d5be0644b81470d40ebb7b7d8c4c2c9d6f1037dce7 damin.f \
    32abc7723ee059fd82fb767fc020622f8aaa6d64ce9b5ecaaf4423c1cfa584c4 housh.f \
    d8e2f9b353c0197e95909d677bd61173661da4dead206632345c9c4b916bf52c init.f \
    85c0bddc8b03976c7714cf70119e5dd185eb7e6d9c56da0c807f65dc5d1c91e5 tr2.f \
    2b83441e2f8943a861ad9a45d6a55fae111c862a5d40892dcba1f5221eea7983 dsvdc.f \
    cdf3c0a33af4950dc115ce0d6c1238164a89a6195cf2bb9679a3ee47b0380e35 dqrdc.f > expected.sha256; \
  sha256sum -c expected.sha256; \
  curl -fsSL -o mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; \
  tar -xjf mm.tar.bz2 -C bin --strip-components=1 bin/micromamba; \
  test "$(./bin/micromamba --version)" = 2.10.0; \
  MAMBA_ROOT_PREFIX=/work/mamba ./bin/micromamba create -y -q -p /work/fortran -c conda-forge gfortran_linux-64=16.2.0 libblas=3.11.0; \
  ./bin/micromamba --version > micromamba-version.txt; \
  ./bin/micromamba list -p /work/fortran > environment.txt; \
  /work/fortran/bin/x86_64-conda-linux-gnu-gfortran --version | head -1 > compiler.txt' || { echo 'FETCH-FAILED'; exit 1; }
cp "$SCR"/{dtls-doc,dtls.f,bidiag.f,cancel.f,damin.f,housh.f,init.f,tr2.f,dsvdc.f,dqrdc.f,expected.sha256,environment.txt,compiler.txt,micromamba-version.txt} "$E/"
cp "$here/impl/driver.f90" "$SCR/driver.f90"

echo '== build and run the reconstructed driver in section 9.1 against the fixed section 9.2 input'
tools/sandbox.sh "$ID" -- sh -c 'set -eu; cd /work; \
  sed -n "320,326s/^       //p" dtls-doc > data.txt; \
  for f in dtls bidiag cancel damin housh init tr2 dsvdc dqrdc; do tr -d "\\032" < "$f.f" > "$f.clean.f"; done; \
  /work/fortran/bin/x86_64-conda-linux-gnu-gfortran -O2 -std=legacy -L/work/fortran/lib -Wl,-rpath,/work/fortran/lib \
    -o dtls-example driver.f90 dtls.clean.f bidiag.clean.f cancel.clean.f damin.clean.f housh.clean.f init.clean.f tr2.clean.f dsvdc.clean.f dqrdc.clean.f -lblas; \
  timeout 300 ./dtls-example < data.txt > output.txt; cat output.txt
' > "$E/recipe-run.log"
cat "$E/recipe-run.log"
cp "$SCR/output.txt" "$E/run-pass2.txt"
value="$(awk -f "$here/impl/extract-value.awk" "$E/recipe-run.log")"
test -n "$value"
echo "VALUE DTLS example X(1,1) $value"
