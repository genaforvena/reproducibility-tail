#!/usr/bin/env bash
# Rebuild and rerun the CircNNTSR 1.0-1 Turtle M=2 log-likelihood claim.
#
# The original 2010 R package has no NAMESPACE file and cannot be installed by
# current R. The only patch adds export metadata; the estimator and data remain
# byte-for-byte from the registered archive. Two independent unpack/install/run
# passes must agree. Network is used only in the sandbox fetch step.
set -euo pipefail
ID=fernandez-duran-gregorio-2010-nnts-turtles-m2-loglik
URL=https://cran.r-project.org/src/contrib/Archive/CircNNTSR/CircNNTSR_1.0-1.tar.gz
SHA=f3da37b111232d4b3941921cfa69d1dbc6a12cf11e92cf1198b5430828ad0679
MM_SHA=9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b
BIN_SHA=701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
rm -rf "$SCRATCH"
mkdir -p "$E" "$SCRATCH"
cp "$E/environment.lock" "$SCRATCH/environment.lock"
cp "$E/micromamba.tar.bz2" "$SCRATCH/micromamba.tar.bz2"
cp "$here/impl/NAMESPACE" "$SCRATCH/NAMESPACE"
cd "$root"

tools/sandbox.sh --fetch "$ID" -- bash -c "set -e; \
  curl -fsSL -o /work/CircNNTSR.tar.gz '$URL'; \
  echo '$SHA  /work/CircNNTSR.tar.gz' | sha256sum -c -; \
  echo '$MM_SHA  /work/micromamba.tar.bz2' | sha256sum -c -; \
  mkdir -p /work/bin; tar -xjf /work/micromamba.tar.bz2 -C /work bin/micromamba; \
  echo '$BIN_SHA  /work/bin/micromamba' | sha256sum -c -; \
  /work/bin/micromamba create -y -q -p /work/r -r /work/mamba -f /work/environment.lock"

tools/sandbox.sh "$ID" -- bash -c 'set -e; \
  cp /work/NAMESPACE /work/NAMESPACE.used; \
  for pass in 1 2; do \
    rm -rf "/work/pass$pass" "/work/lib$pass"; mkdir -p "/work/pass$pass" "/work/lib$pass"; \
    tar -xzf /work/CircNNTSR.tar.gz -C "/work/pass$pass"; \
    cp /work/NAMESPACE.used "/work/pass$pass/CircNNTSR/NAMESPACE"; \
    /work/r/bin/R CMD INSTALL --library="/work/lib$pass" "/work/pass$pass/CircNNTSR"; \
    R_LIBS="/work/lib$pass" /work/r/bin/Rscript -e '\''library(CircNNTSR); data(Turtles_radians); fit <- nntsmanifoldnewtonestimation(Turtles_radians, M=2); cat(sprintf("VALUE turtles_m2_loglik %.10f\\n", fit$loglik))'\'' > "/work/pass$pass.log"; \
  done; \
  v1=$(awk '\''/^VALUE / {print $3}'\'' /work/pass1.log); \
  v2=$(awk '\''/^VALUE / {print $3}'\'' /work/pass2.log); \
  test -n "$v1" && test "$v1" = "$v2"; \
  cat /work/pass1.log; cp /work/pass1.log /work/recipe-pass1.log; cp /work/pass2.log /work/recipe-pass2.log' \
  > "$E/recipe-run.log" 2>&1
cat "$E/recipe-run.log"
cp "$SCRATCH/recipe-pass1.log" "$E/recipe-pass1.log"
cp "$SCRATCH/recipe-pass2.log" "$E/recipe-pass2.log"
