#!/usr/bin/env bash
# Rebuilds and reruns pillai-stuart-thiery-2012-mala-opt-accept: the asymptotic optimal MALA mean acceptance
# probability, maximizer of h(l) = l * alpha(l), alpha(l) = E[min(1, exp(Z_l))], Z_l ~ N(-l^3/4, l^3/2)
# (Pillai, Stuart, Thiery 2012, Section 3.3). Registered value 0.574, tol 0.0005.
# Everything that runs code goes through tools/sandbox.sh. The host only reads results.
#
# Fetch (the only network step, inside the sandbox): the arXiv v3 source archive. It holds the paper TeX and one
# EPS figure, and no executable author code; that is the G1 original attempt, logged in evidence/fetch.log.
# The archive's SHA-256 does not match the registered value in the queue entry; both are logged, and the
# content checks (claim lines and model definition in aap828.tex) are what ties the run to the paper.
#
# Basis: reimplemented. impl/mala_accept.py is written from the paper's text (model and speed function at
# aap828.tex lines ~1107-1155; claim at lines 1197-1199 and 1229-1231).
set -uo pipefail
ID=pillai-stuart-thiery-2012-mala-opt-accept
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
I="$root/reports/$ID/impl"
mkdir -p "$E"
cd "$root"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$SCRATCH/impl" && cp "$I/mala_accept.py" "$SCRATCH/impl/"
LOG="${LOG:-$E/recipe-run.log}"
exec > >(tee "$LOG") 2>&1
REG_SHA=ace01cef661340e3cd5c0b62de778e5cbb03fee10512af7951e4d2f508a736

echo "== fetch: arXiv v3 source (hash logged against the registered value), content checks, G1 original attempt"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; mkdir -p /work/src /work/run; cd /work/src; \
  curl -sSL -m 120 -o src.tar https://arxiv.org/src/1103.0542v3; sha256sum src.tar; echo registered=$REG_SHA; \
  tar -tf src.tar; tar -xf src.tar aap828.tex; \
  grep -c -F 'achieved at an average acceptance probability \$0.574\$' aap828.tex || true; \
  grep -c -F 'Q^N(x,\\xi^N) \\approx\\Normal' aap828.tex || true; \
  grep -c -F 'h(\\ell) = \\ell\\alpha(\\ell)' aap828.tex || true; \
  grep -n -F 'alpha^{\\star} =0.574' aap828.tex || true; \
  echo 'G1 original attempt: archive has no executable author code (listing above)'" > "$E/fetch.log" 2>&1 || { echo "FETCH-FAILED"; cat "$E/fetch.log"; exit 1; }
cat "$E/fetch.log"

echo "== reimplementation, pass 1 (grid 20000, quadrature 200000; fresh run directory, no network)"
tools/sandbox.sh "$ID" -- sh -c "rm -rf /work/run && mkdir -p /work/run && cp /work/impl/mala_accept.py /work/run/ && cd /work/run && python3 -I mala_accept.py 20000 200000; echo python_exit=\$?" > "$E/run-pass1.log" 2>&1
grep -E "CHECK|VALUE|python_exit|Error" "$E/run-pass1.log"

echo "== reimplementation, pass 2 (different grid 40000, quadrature 400000; fresh run directory)"
tools/sandbox.sh "$ID" -- sh -c "rm -rf /work/run && mkdir -p /work/run && cp /work/impl/mala_accept.py /work/run/ && cd /work/run && python3 -I mala_accept.py 40000 400000; echo python_exit=\$?" > "$E/run-pass2.log" 2>&1
grep -E "VALUE|python_exit|Error" "$E/run-pass2.log"
echo "VALUE optimal_mala_acceptance_probability $(grep -o 'VALUE optimal_mala_acceptance_probability [0-9.]*' "$E/run-pass1.log" | awk '{print $3}')"
