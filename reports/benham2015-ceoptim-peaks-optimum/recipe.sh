#!/usr/bin/env bash
set -euo pipefail

ID=benham2015-ceoptim-peaks-optimum
ARCHIVE_URL=https://cran.r-project.org/src/contrib/Archive/CEoptim/CEoptim_1.1.tar.gz
ARCHIVE_SHA=7d08616170e9a9fea467f91c9b74d6c767807684d34fdb9fd714554e4b101d8c
MICROMAMBA_SHA=ac4e93e4e20c41525042e7c789efc6a3a615a954dfed52afebe83ddafe4199ad
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$SCRATCH"
cp "$E/conda-explicit.txt" "$SCRATCH/conda-explicit.txt"
cp "$E/peaks.R" "$SCRATCH/peaks.R"
# micromamba is fetched from the versioned URL in the fetch step (the local copy in evidence is from the old latest tarball, sha 9a97...).
LOG="${LOG:-$E/recipe-run.txt}"
exec > >(tee "$LOG") 2>&1
cd "$root"

echo '== fetch and verify CEoptim 1.1 source archive; build pinned R environment'
tools/sandbox.sh --fetch "$ID" -- bash -c "set -euo pipefail; cd /work; \
  curl -fsSL --max-time 120 -o CEoptim_1.1.tar.gz '$ARCHIVE_URL'; \
  echo '$ARCHIVE_SHA  CEoptim_1.1.tar.gz' | sha256sum -c -; \
  curl -fsSL --max-time 120 -o micromamba.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/2.10.0; \
  echo '$MICROMAMBA_SHA  micromamba.tar.bz2' | sha256sum -c -; \
  tar -xjf micromamba.tar.bz2 bin/micromamba; \
  ./bin/micromamba --version; \
  rm -rf /work/env; \
  ./bin/micromamba create -y -p /work/env --file /work/conda-explicit.txt; \
  /work/env/bin/R --version | head -2" > "$E/fetch-and-build-env.txt" 2>&1 || { cat "$E/fetch-and-build-env.txt"; exit 1; }
cat "$E/fetch-and-build-env.txt"

echo '== G1 original attempt, pass 1: install authors package and run Section 5.1 code'
tools/sandbox.sh "$ID" -- bash -c 'set -euo pipefail; mkdir -p /work/lib; \
  /work/env/bin/R CMD INSTALL --library=/work/lib /work/CEoptim_1.1.tar.gz; \
  R_LIBS=/work/lib /work/env/bin/Rscript /work/peaks.R' \
  > "$E/original-attempt.txt" 2>&1 || { cat "$E/original-attempt.txt"; exit 1; }
cat "$E/original-attempt.txt"

echo '== pass 2: repeat the paper code with seed 1234 in the same pinned environment'
tools/sandbox.sh "$ID" -- bash -c 'set -euo pipefail; \
  R_LIBS=/work/lib /work/env/bin/Rscript /work/peaks.R' \
  > "$E/pass2.txt" 2>&1 || { cat "$E/pass2.txt"; exit 1; }
cat "$E/pass2.txt"
grep '^VALUE ' "$E/original-attempt.txt"
grep '^VALUE ' "$E/pass2.txt"
