#!/usr/bin/env bash
# Rebuilds and reruns barabesi-pratelli-2012-universal-generator-poisson-lambda100: expected number of proposal
# iterations E_tau of the universal rejection generator for Poisson(100), tau = round(100) = 100
# (Barabesi & Pratelli 2012, arXiv:1211.0815v1, Section 2 expected-complexity formula; Table I, row A_m*, col 100).
# Registered value 1.58, tol 0.005. Everything that runs code goes through tools/sandbox.sh.
#
# Fetch (inside the sandbox, with network): arXiv v1 PDF. It holds paper text only, no executable author code
# (G1 original attempt: not-possible, logged in evidence/fetch.log). The SHA-256 matches the registered value.
#
# Basis: reimplemented. impl/barabesi_eci.py is written from Section 2 (Result 1, inequality (3), Result 2,
# sigma-tilde and E_tau definitions) and Section 3 (Poisson c.f.). Two passes: 200000 and 400000 Simpson panels.
set -uo pipefail
ID=barabesi-pratelli-2012-universal-generator-poisson-lambda100
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
I="$root/reports/$ID/impl"
mkdir -p "$E"
cd "$root"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$SCRATCH/impl" && cp "$I/barabesi_eci.py" "$SCRATCH/impl/"
LOG="${LOG:-$E/recipe-run.log}"
exec > >(tee "$LOG") 2>&1

echo "== fetch: arXiv v1 PDF (hash logged against the registered value), G1 original attempt"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; mkdir -p /work/src; cd /work/src; \
  curl -sSL -m 120 -o paper.pdf https://arxiv.org/pdf/1211.0815v1; sha256sum paper.pdf; \
  echo registered=463b46d74c124a90b52323e415c32883e8000b03db699c3e372faa911af2214f; \
  echo 'G1 original attempt: the arXiv PDF is paper text only; no executable author code'" > "$E/fetch.log" 2>&1 || { echo "FETCH-FAILED"; cat "$E/fetch.log"; exit 1; }
cat "$E/fetch.log"

echo "== reimplementation, pass 1 (200000 panels)"
tools/sandbox.sh "$ID" -- sh -c "rm -rf /work/run && mkdir -p /work/run && cp /work/impl/barabesi_eci.py /work/run/ && cd /work/run && python3 -I barabesi_eci.py 200000; echo python_exit=\$?" > "$E/run-pass1.log" 2>&1
grep -E "CHECK|RESULT|VALUE|python_exit|Error" "$E/run-pass1.log"

echo "== reimplementation, pass 2 (400000 panels, fresh run directory)"
tools/sandbox.sh "$ID" -- sh -c "rm -rf /work/run && mkdir -p /work/run && cp /work/impl/barabesi_eci.py /work/run/ && cd /work/run && python3 -I barabesi_eci.py 400000; echo python_exit=\$?" > "$E/run-pass2.log" 2>&1
grep -E "RESULT|VALUE|python_exit|Error" "$E/run-pass2.log"
echo "VALUE poisson_lambda_100_expected_proposals $(grep -o 'VALUE poisson_lambda_100_expected_proposals [0-9.]*' "$E/run-pass1.log" | awk '{print $3}')"
