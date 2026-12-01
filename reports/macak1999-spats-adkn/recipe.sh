#!/usr/bin/env bash
# Bounded diagnostic recipe for macak1999-spats-adkn.
# The registered 50M-particle claim is blocked on the scout's runtime estimate: the authors' 500k sample did not finish in 230s CPU. This recipe rebuilds the authors' source with the minimal name-compatibility patch and caps the sample diagnostic at 240s.
set -euo pipefail
ID=macak1999-spats-adkn
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SCR="/mnt/mishe-scratch/reproducibility-tail/$ID"
mkdir -p "$SCR"
cp "$ROOT/reports/$ID/evidence/adkn_v1_0.tar.gz" "$SCR/adkn_v1_0.tar.gz"
sha256sum -c <(printf '%s  %s\n' cd28d8b10b25c47319ecae088bb191afa214dab92b94136bd482027c58415fb4 "$SCR/adkn_v1_0.tar.gz")
tools/sandbox.sh "$ID" -- bash -lc '
  set -euo pipefail
  mkdir -p /work/replay-pristine
  tar -xzf /work/adkn_v1_0.tar.gz -C /work/replay-pristine
  cd /work/replay-pristine/SPATS99-4
  if g++ -O2 SPATS.C -lm -o SPATS > /work/replay-original-compile.log 2>&1; then
    echo "unexpected: original compile succeeded"
  else
    echo "original compile failed as recorded"
  fi
  cp -a /work/replay-pristine/SPATS99-4 /work/replay-patched
  cd /work/replay-patched
  perl -pi -e "s/\\babs\\b/spats_abs/g" FUNCTION.H SPATS_GE.C SPATS_SC.C
  g++ -O2 SPATS.C -lm -o SPATS > /work/replay-patched-compile.log 2>&1
  set +e
  timeout --signal=TERM --kill-after=5 240s ./SPATS > /work/replay-sample.stdout 2> /work/replay-sample.stderr
  rc=$?
  set -e
  echo "sample_run_exit=$rc (124 means the 240s diagnostic cap fired)"
  grep -E "Number of particles collected here|Total number of particles" SPATS.OUT || true
  echo "No VALUE line is produced: the registered 50M claim was not run."
'
