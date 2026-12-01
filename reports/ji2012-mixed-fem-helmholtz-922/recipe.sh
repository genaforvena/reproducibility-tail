#!/usr/bin/env bash
set -euo pipefail
ID=ji2012-mixed-fem-helmholtz-922
URL=https://calgo.acm.org/922.zip
SHA=de1aaf1c2f82294dede937b02d3d5e383b82b38df7fe15daa1a076d43aec59be
MAMBA_SHA=9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCRATCH="/mnt/mishe-scratch/reproducibility-tail/$ID"
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E" "$SCRATCH"
cp "$here/impl/sptarn.m" "$SCRATCH/sptarn.m"
cp "$E/octave-explicit-linux-64.lock" "$SCRATCH/octave-linux-64.lock"
cd "$root"

echo '== fetch pinned archive and create pinned sandbox-local Octave 9.4.0 environment'
tools/sandbox.sh --fetch "$ID" -- bash -c "set -euo pipefail; rm -rf /work/unpacked /work/bin /work/octave /work/micromamba.tar.bz2 /work/922.zip; mkdir -p /work/unpacked /work/bin; curl -fL '$URL' -o /work/922.zip; echo '$SHA  /work/922.zip' | sha256sum -c -; unzip -q /work/922.zip -d /work/unpacked; curl -fL https://micro.mamba.pm/api/micromamba/linux-64/latest -o /work/micromamba.tar.bz2; echo '$MAMBA_SHA  /work/micromamba.tar.bz2' | sha256sum -c -; tar -xjf /work/micromamba.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; test \"\$(/work/bin/micromamba --version)\" = 2.10.0; /work/bin/micromamba create -y -q -p /work/octave -f /work/octave-linux-64.lock; /work/bin/micromamba run -p /work/octave octave --version | head -1"

echo '== run authors documented unit-square case with the separately recorded missing-solver compatibility implementation'
tools/sandbox.sh "$ID" -- bash -c 'cd /work/unpacked/922/Matlab/Drivers && printf "\047unitsquare\047\n16\n4\n" | /work/bin/micromamba run -p /work/octave octave --quiet --path /work:/work/unpacked/922/Matlab/Src --eval mixFemTE' 2>&1 | tee "$LOG"
value="$(awk '/k =/ {want=1; next} want && NF {print $1; exit}' "$LOG")"
test -n "$value"
echo "VALUE FIRST_TE_UNIT_SQUARE_N16 $value"
