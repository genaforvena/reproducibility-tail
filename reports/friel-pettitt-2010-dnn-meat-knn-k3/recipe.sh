#!/usr/bin/env bash
# Rebuilds and reruns friel-pettitt-2010-dnn-meat-knn-k3: test misclassification proportion of the authors'
# knn.m (Friel and Pettitt 2010, Section 5.2.1) at k = 3 on the fixed 171-row meat test set.
# Everything that runs the authors' code or Octave goes through tools/sandbox.sh. The host only reads results.
#
# Fetch (the only network step, inside the sandbox): knn.m and cross_valid_knn.m from the author host, checked
# against the registered SHA-256 values; the two .dat files (60 train, 171 test rows), hashes recorded. The author
# host's TLS certificate does not match its name, so the fetch uses curl -k; the integrity check is the pinned
# SHA-256 of knn.m and cross_valid_knn.m, and the dataset row counts. Octave 11.3.0 (conda-forge, micromamba) into
# /work/octave if missing.
#
# G1 original attempt: the authors' knn.m with the driver (impl/run_knn_k3.m, which only calls knn(3, ...)) under
# Octave with no mode function: it fails with "'mode' undefined" (log kept). knn.m calls MATLAB's built-in mode.
#
# Patch (basis patched): impl/mode.m, a shim that implements MATLAB's documented mode (most frequent value,
# smallest on ties) with builtins only. knn.m and the data are not edited.
#
# Claim: meat_knn_k3_test_misclassification_rate vs paper 0.35, tol 0.005 (queue entry).
set -uo pipefail
ID=friel-pettitt-2010-dnn-meat-knn-k3
BASE=https://mathsci.ucd.ie/~nial/dnn
KNN_SHA=70e0e23e54d4ab661b19c180076a4d2afdbab81063a1d9ed5f620aeb8c2f9368
CV_SHA=7aaba5a405f450c51de8ad16cea7eaafb8798681daf258ff4c21ab10d6f3c429
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: author files (knn.m and cross_valid_knn.m sha256-checked), datasets; octave if missing"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; mkdir -p /work/tree /work/run; cd /work/tree; \
  for u in $BASE/matlab_code/knn.m $BASE/matlab_code/cross_valid_knn.m $BASE/datasets/meat_stan_training.dat $BASE/datasets/meat_stan_test.dat; do curl -kfsSL -o \"\$(basename \$u)\" \"\$u\"; done; \
  echo '$KNN_SHA  knn.m' | sha256sum -c -; echo '$CV_SHA  cross_valid_knn.m' | sha256sum -c -; \
  sha256sum meat_stan_training.dat meat_stan_test.dat; wc -l meat_stan_training.dat meat_stan_test.dat; \
  test -x /work/octave/bin/octave || { curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; mkdir -p /work/bin; tar -xjf /work/mm.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/octave -c conda-forge octave; }; \
  /work/octave/bin/octave --no-gui --no-history --quiet --version | head -1" > "$E/fetch.log" 2>&1 || { echo "FETCH-FAILED"; cat "$E/fetch.log"; exit 1; }
cat "$E/fetch.log"

echo "== G1 original attempt: authors' knn.m with the driver, no mode shim"
cp "$root/reports/$ID/impl/run_knn_k3.m" "$SCRATCH/" 2>/dev/null || true
tools/sandbox.sh "$ID" -- sh -c "mkdir -p /work/run && cp /work/run_knn_k3.m /work/run/ && cd /work/run && rm -f mode.m && PATH=/work/octave/bin:\$PATH octave --no-gui --no-history --quiet run_knn_k3.m; echo octave_exit=\$?" > "$E/original-attempt-no-mode.log" 2>&1
grep -E "octave_exit=|error:" "$E/original-attempt-no-mode.log" | head -3

echo "== patched run, pass 1 (mode shim, fresh run directory)"
cp "$root/reports/$ID/impl/mode.m" "$SCRATCH/"
tools/sandbox.sh "$ID" -- sh -c "rm -rf /work/run && mkdir -p /work/run && cp /work/run_knn_k3.m /work/mode.m /work/run/ && cd /work/run && PATH=/work/octave/bin:\$PATH octave --no-gui --no-history --quiet run_knn_k3.m; echo octave_exit=\$?" > "$E/run-pass1.log" 2>&1
cat "$E/run-pass1.log" | grep -E "VALUE|misclassified|octave_exit"

echo "== patched run, pass 2 (same command, fresh run directory: repeatability)"
tools/sandbox.sh "$ID" -- sh -c "rm -rf /work/run && mkdir -p /work/run && cp /work/run_knn_k3.m /work/mode.m /work/run/ && cd /work/run && PATH=/work/octave/bin:\$PATH octave --no-gui --no-history --quiet run_knn_k3.m; echo octave_exit=\$?" > "$E/run-pass2.log" 2>&1
cat "$E/run-pass2.log" | grep -E "VALUE|misclassified|octave_exit"
echo "VALUE meat_knn_k3_test_misclassification_rate $(grep -o 'VALUE meat_knn_k3_test_misclassification_rate [0-9.]*' "$E/run-pass1.log" | awk '{print $3}')"
