#!/usr/bin/env bash
set -euo pipefail
ID=kong2013-sbs-ffcm-mean-f100
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
mkdir -p "$here/evidence"
LOG="${LOG:-$here/evidence/recipe-run.log}"
exec > >(tee "$LOG") 2>&1
W=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$W" "$here/evidence"
SOURCE_URL=http://graphics.med.yale.edu/sbs/sbs_ffcm_simul.c
PAPER_URL=https://arxiv.org/src/1411.2548v1
SOURCE_SHA=0c680e2161d8f2181a2187154aa695b1f34c558c40a5e954983116de8ce3596a
PAPER_SHA=fc82ed0763764e35830a2010409a8d9bc8c6b0c75a56198f2d80d77abed01bce

# Fetch only public artifacts, with network confined to this sandbox step.
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; curl -fL --retry 2 -o /work/sbs_ffcm_simul.c '$SOURCE_URL'; curl -fL --retry 2 -o /work/arxiv-1411.2548v1.tar.gz '$PAPER_URL'; echo '$SOURCE_SHA  /work/sbs_ffcm_simul.c' | sha256sum -c -; echo '$PAPER_SHA  /work/arxiv-1411.2548v1.tar.gz' | sha256sum -c -"
cp "$W/sbs_ffcm_simul.c" "$here/evidence/sbs_ffcm_simul.c"
cp "$W/arxiv-1411.2548v1.tar.gz" "$here/evidence/arxiv-1411.2548v1.tar.gz"
sha256sum "$here/evidence/sbs_ffcm_simul.c" "$here/evidence/arxiv-1411.2548v1.tar.gz" > "$here/evidence/source-hashes.txt"

tools/sandbox.sh "$ID" -- sh -c 'set -e; cd /work; gcc --version | head -1 > /work/gcc-version.txt; gcc -O2 -std=gnu89 sbs_ffcm_simul.c -lm -o sbs_ffcm_simul; ./sbs_ffcm_simul -f 100 -r 1000 -a 0.3333333333333333 -b 0.09090909090909091 -c 0.4329004329004329 -d 0.14285714285714285 -A 1 -B 1 -C 1 -D 1 > /work/attempt1.stdout 2>&1; cp /work/_1.00 /work/attempt1.output; ./sbs_ffcm_simul -f 100 -r 1000 -a 0.3333333333333333 -b 0.09090909090909091 -c 0.4329004329004329 -d 0.14285714285714285 -A 1 -B 1 -C 1 -D 1 > /work/attempt2.stdout 2>&1; cp /work/_1.00 /work/attempt2.output; cmp /work/attempt1.output /work/attempt2.output; cmp /work/attempt1.stdout /work/attempt2.stdout; awk '\''/Theoretical results/{s=1; next} s && $1=="Avg" {print $2; exit}'\'' /work/attempt2.output > /work/value.txt; test -s /work/value.txt; cat /work/gcc-version.txt; grep -A1 -B1 "Avg" /work/attempt2.output; cat /work/value.txt'
cp "$W/gcc-version.txt" "$here/evidence/gcc-version.txt"
cp "$W/attempt1.stdout" "$here/evidence/attempt1.stdout"
cp "$W/attempt2.stdout" "$here/evidence/attempt2.stdout"
cp "$W/attempt1.output" "$here/evidence/attempt1.output"
cp "$W/attempt2.output" "$here/evidence/attempt2.output"
VALUE=$(cat "$W/value.txt")
echo "VALUE mean_read_length_f100 $VALUE"
