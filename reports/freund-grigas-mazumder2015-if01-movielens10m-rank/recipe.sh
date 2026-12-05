#!/usr/bin/env bash
# Rebuild and rerun the bounded IF-(0,1) diagnostic. It does not settle the
# registered rank because Table 3 uses a lower bound pooled across nine methods.
set -euo pipefail
ID=freund-grigas-mazumder2015-if01-movielens10m-rank
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../../.." && pwd)"
E="$root/reports/$ID/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
cd "$root"
mkdir -p "$SCRATCH"
cp "$here/impl/lsqr.m" "$here/impl/run_if01.m" "$E/octave-lock.txt" "$SCRATCH/"

# Fetch only the cited public source and public dataset in fetch mode.
tools/sandbox.sh --fetch "$ID" -- bash -lc 'set -euo pipefail
mkdir -p /work/bin
git clone -q https://github.com/paulgrigas/InFaceExtendedFW-MatrixCompletion /work/author-code
git -C /work/author-code checkout -q a83bec2518bba31a4f35c14b38542ccd10bddf6f
curl -fLsS -o /work/ml-10m.zip https://files.grouplens.org/datasets/movielens/ml-10m.zip
echo "813c411ccb6122564edfe752e7f80c4dcc5aa25fa94c93622f6877a7ba252862  /work/ml-10m.zip" | sha256sum -c -
unzip -q /work/ml-10m.zip -d /work/data
cp /work/data/ml-10M100K/ratings.dat /work/ratings.dat
curl -fLsS https://micro.mamba.pm/api/micromamba/linux-64/2.10.0 | tar -xj -C /work/bin --strip-components=1 bin/micromamba
test "$(/work/bin/micromamba --version)" = 2.10.0
MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/octave --file /work/octave-lock.txt'

tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail
cp /work/run_if01.m /work/
cd /work
/work/bin/micromamba run -p /work/octave octave --quiet --eval "addpath(\"/work\",\"-begin\"); addpath(\"/work/author-code/solver\"); addpath(\"/work/author-code/experiments\"); addpath(\"/work/author-code/experiments/paper-experiments\"); [no_obs,Omega,irow,jcol,Xobs_vec]=read_movielens_10M(); save(\"movielens_10M.mat\",\"no_obs\",\"Omega\",\"irow\",\"jcol\",\"Xobs_vec\");"
/work/bin/micromamba run -p /work/octave octave --quiet --eval "addpath(\"/work\",\"-begin\"); addpath(\"/work/author-code/solver\"); addpath(\"/work/author-code/experiments\"); addpath(\"/work/author-code/experiments/paper-experiments\"); cd(\"/work\"); run_if01;"' > "$E/diagnostic-recipe.log" 2>&1
cat "$E/diagnostic-recipe.log"
