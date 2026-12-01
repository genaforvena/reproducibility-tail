#!/usr/bin/env bash
# Re-fetch the registered archive, provision the pinned compiler, and repeat the original compile attempt.
set -euo pipefail
ID=winkler1985-groebner-basis-628
URL=https://netlib.org/toms/628.gz
SHA=fba15d82874a9e4cbfa0c35bb3fff0ea1ec5151fa10c78c170427ad2de785e97
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
rm -rf "$SCR"
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail; cd /work; curl -fL --retry 2 -o 628.gz '$URL'; echo '$SHA  628.gz' | sha256sum -c -; gzip -dc 628.gz > 628.txt; curl -fLs https://micro.mamba.pm/api/micromamba/linux-64/latest -o micromamba.tar.bz2; tar -xjf micromamba.tar.bz2 -C /work bin/micromamba; /work/bin/micromamba --version > micromamba-version.txt; /work/bin/micromamba create -y -q -p /work/env -c conda-forge 'gfortran_linux-64=16.2.0' 'make=4.4.1'"
if tools/sandbox.sh "$ID" -- bash -lc 'cd /work; /work/bin/micromamba run -p /work/env x86_64-conda-linux-gnu-gfortran -ffixed-form -x f77 628.txt -o groeb' > "$SCR/original-retry.txt" 2>&1; then
  echo 'Unexpectedly compiled the archive as received; inspect the new output before changing the verdict.'
else
  cat "$SCR/original-retry.txt"
  echo 'Original compile failed as observed; no value was produced because the registered polynomial system is unavailable.'
fi
