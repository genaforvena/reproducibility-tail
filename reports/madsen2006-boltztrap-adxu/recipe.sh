#!/usr/bin/env bash
# Fetch and verify the CPC archive, then run its shipped CoSb3 example through the
# authors' x_trans wrapper and prebuilt BoltzTrap executable. All archive handling
# and execution occur in the per-paper sandbox; network is enabled only for fetch.
set -euo pipefail
ID=madsen2006-boltztrap-adxu
URL=https://elsevier.digitalcommonsdata.com/public-files/datasets/9gx4dy6j9c/files/4152995b-aac9-4dab-8c12-884bbdd44b92/file_downloaded
SHA=b64d260e26c468015f82a44af148ae0ca1d11e7ecd92ffc9c2fd847beb31cbdd
REF_SHA=3f81719614484855f398cfaa37787f60178e9d07d5ae022810e90e58186e5d35
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
tools/sandbox.sh --fetch "$ID" -- bash -c "set -euo pipefail; cd /work; curl -fL --retry 2 -o adxu_v1_0.tar.gz '$URL'; echo '$SHA  /work/adxu_v1_0.tar.gz' | sha256sum -c -; mkdir -p unpacked; tar -xzf adxu_v1_0.tar.gz -C unpacked; echo '$REF_SHA  /work/unpacked/CoSb3/CoSb3.trace' | sha256sum -c -; curl -fL --retry 2 -o micromamba.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; mkdir -p micromamba-bin; tar -xjf micromamba.tar.bz2 -C micromamba-bin bin/micromamba; MAMBA_ROOT_PREFIX=/work/mamba /work/micromamba-bin/bin/micromamba create -y -q -p /work/tcsh-env -c conda-forge 'tcsh=6.24.16'"
tools/sandbox.sh "$ID" -- bash -c 'set -euo pipefail; /work/tcsh-env/bin/tcsh --version; cd /work/unpacked/CoSb3; /work/tcsh-env/bin/tcsh -f ../NEW_BoltzTrap/x_trans BoltzTrap > /work/run.log 2>&1; cat /work/run.log; sha256sum CoSb3.trace; awk '\''$1 == "0.4048" && $2 == "50.0000" { printf "VALUE CoSb3_S_Ef04048_T50_VK %.8g\n", $5; found=1; exit } END { if (!found) exit 1 }'\'' CoSb3.trace'
