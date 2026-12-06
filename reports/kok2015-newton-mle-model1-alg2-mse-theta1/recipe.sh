#!/usr/bin/env bash
# Clean rebuild and rerun of Kok et al. (2015), Table 1, Model 1, ALG2 MSE.
set -euo pipefail
ID=kok2015-newton-mle-model1-alg2-mse-theta1
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
W="/mnt/mishe-scratch/reproducibility-tail/$ID"
LOG="${LOG:-$here/evidence/recipe-run.log}"
mkdir -p "$(dirname "$LOG")"
rm -rf "$W"
mkdir -p "$W"
cp "$here/impl/run_kok.m" "$W/run_kok.m"
cp "$here/evidence/octave-explicit.txt" "$W/octave-explicit.txt"
cd "$root"
exec > >(tee "$LOG") 2>&1

SOURCE=https://codeload.github.com/compops/newton-sysid2015/tar.gz/2836e79757eb4ad85fef24a9851f3dddd3ec09d9
SOURCE_SHA=e4ba6bc1a82ede51ff62b693c3527cf1f29eafa3949962892a56f015cbc89ece
MM=https://micro.mamba.pm/api/micromamba/linux-64/2.10.0
MM_SHA=9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b

echo '== fetch the pinned source commit and pinned micromamba'
SANDBOX_WALL_SECONDS=120 tools/sandbox.sh --fetch "$ID" -- sh -c "curl -fsSL -o /work/source.tar.gz '$SOURCE' && curl -fsSL -o /work/micromamba.tar.bz2 '$MM' && echo '$SOURCE_SHA  /work/source.tar.gz' | sha256sum -c - && echo '$MM_SHA  /work/micromamba.tar.bz2' | sha256sum -c - && mkdir -p /work/bin && tar -xjf /work/micromamba.tar.bz2 -C /work/bin --strip-components=1"

echo '== create Octave 10.3.0 from the explicit conda-forge package lock'
SANDBOX_WALL_SECONDS=600 tools/sandbox.sh --fetch "$ID" -- sh -c 'MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -vv --prefix /work/octave --file /work/octave-explicit.txt'

echo '== unpack the authors’ source archive'
tools/sandbox.sh "$ID" -- sh -c 'mkdir -p /work/source && tar -xzf /work/source.tar.gz -C /work/source --strip-components=1 && test -d /work/source/linearizationApproximation && test -d /work/source/data/example1_T1000'

echo '== run independent dataset halves concurrently in separate sandboxes'
run_started=$(date +%s)
tools/sandbox.sh "$ID" -- bash -c 'rm -f /work/part-1.tsv; cd /work/source/linearizationApproximation; OCTAVE_HOME=/work/octave /work/octave/bin/octave-cli --no-gui --quiet --eval "addpath(\"/work\"); run_kok(1,50,\"/work/part-1.tsv\",false)"' > "$W/pass-1.log" 2>&1 &
pid1=$!
tools/sandbox.sh "$ID" -- bash -c 'rm -f /work/part-2.tsv; cd /work/source/linearizationApproximation; OCTAVE_HOME=/work/octave /work/octave/bin/octave-cli --no-gui --quiet --eval "addpath(\"/work\"); run_kok(51,100,\"/work/part-2.tsv\",false)"' > "$W/pass-2.log" 2>&1 &
pid2=$!
status=0
wait "$pid1" || status=$?
wait "$pid2" || status=$?
test "$status" -eq 0
run_seconds=$(($(date +%s) - run_started))

echo '== combine and validate the 100 independently produced rows'
cat "$W/part-1.tsv" "$W/part-2.tsv" > "$W/run-kok-results.tsv"
test "$(wc -l < "$W/run-kok-results.tsv")" -eq 100
awk -F '\t' 'NR != $1 { exit 1 } END { if (NR != 100) exit 1 }' "$W/run-kok-results.tsv"

echo '== compute the registered mean from the combined dataset estimates'
tools/sandbox.sh "$ID" -- bash -c 'cd /work/source/linearizationApproximation; OCTAVE_HOME=/work/octave /work/octave/bin/octave-cli --no-gui --quiet --eval "addpath(\"/work\"); run_kok(101,100,\"/work/run-kok-results.tsv\",true)"' > "$W/aggregate.log" 2>&1
cat "$W/aggregate.log"
echo "DATASET_STAGE_SECONDS $run_seconds"

echo '== verify complete ordered output and retain produced bytes'
test "$(wc -l < "$W/run-kok-results.tsv")" -eq 100
awk -F '\t' 'NR != $1 { exit 1 } END { if (NR != 100) exit 1 }' "$W/run-kok-results.tsv"
cp "$W/run-kok-results.tsv" "$here/evidence/recipe-dataset-estimates.tsv"
cp "$W/pass-1.log" "$here/evidence/recipe-pass-1.log"
cp "$W/pass-2.log" "$here/evidence/recipe-pass-2.log"
cp "$W/aggregate.log" "$here/evidence/recipe-aggregate.log"
