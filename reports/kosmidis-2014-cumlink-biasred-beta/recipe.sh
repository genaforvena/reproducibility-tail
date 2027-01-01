#!/usr/bin/env bash
# Rebuilds and reruns kosmidis-2014-cumlink-biasred-beta: the bias-reduced proportional-odds slope of Example 4.1
# (Kosmidis 2014, Section 4), registered value -1.761, tol 0.0005.
# Everything that runs code goes through tools/sandbox.sh. The host only reads results.
#
# Fetch (the only network step, inside the sandbox): the arXiv v3 source archive, checked against the registered
# SHA-256; the UCL supplement (the authors' R code, the G1 original attempt), which returns a Cloudflare challenge
# (HTTP 403) and is logged as failed; R (r-base) from conda-forge via micromamba into /work/r.
#
# Basis: reimplemented. impl/rbcumlink.R and impl/run_example41.R are written from the paper's text (adjusted score
# eq. (adjustedScore2), c_rs from eq. (add.adj), adjustment eqs (adjustment)/(adjustment2)). The counts are checked
# against brclm.tex in the archive inside the sandbox.
set -uo pipefail
ID=kosmidis-2014-cumlink-biasred-beta
ARX_SHA=1b03b8556173b9803b25da41b8a9548a28e6796de7021634d3d3f4d8d42346c9
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
I="$root/reports/$ID/impl"
mkdir -p "$E"
cd "$root"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$SCRATCH/impl" && cp "$I/rbcumlink.R" "$I/run_example41.R" "$SCRATCH/impl/"
LOG="${LOG:-$E/recipe-run.log}"
exec > >(tee "$LOG") 2>&1

echo "== fetch: arXiv source (sha256-checked), UCL supplement probe (G1 original attempt), R via micromamba"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; mkdir -p /work/src /work/run; cd /work/src; \
  curl -sSL -m 120 -o src.tar https://arxiv.org/src/1204.0105v3; echo '$ARX_SHA  src.tar' | sha256sum -c -; \
  tar -xf src.tar brclm.tex; grep -c -F -- '-1/2   & 8 & 6 & 1 & 0' brclm.tex; grep -c -F -- '1/2   & 18 & 1 & 1 & 0' brclm.tex; \
  echo '--- UCL supplement (authors code), G1 original attempt:'; \
  curl -sS -m 60 -o /work/src/ucl.html -w 'http_code=%{http_code}\n' https://www.ucl.ac.uk/~ucakiko/software.html || true; \
  grep -o -i 'cf-mitigated: [a-z]*' /dev/null || true; head -c 300 /work/src/ucl.html | tr -s ' \n' ' '; echo; \
  test -x /work/r/bin/Rscript || { curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; mkdir -p /work/bin; tar -xjf /work/mm.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/r -c conda-forge r-base; }; \
  /work/r/bin/Rscript --version" > "$E/fetch.log" 2>&1 || { echo "FETCH-FAILED"; cat "$E/fetch.log"; exit 1; }
cat "$E/fetch.log"

echo "== reimplementation run, pass 1 (fresh run directory, no network)"
tools/sandbox.sh "$ID" -- sh -c "rm -rf /work/run && mkdir -p /work/run && cp /work/impl/rbcumlink.R /work/impl/run_example41.R /work/run/ && cd /work/run && PATH=/work/r/bin:\$PATH Rscript --vanilla run_example41.R /work/run; echo rscript_exit=\$?" > "$E/run-pass1.log" 2>&1
grep -E "CHECK|VALUE|rscript_exit|Error" "$E/run-pass1.log"

echo "== reimplementation run, pass 2 (repeatability, fresh run directory)"
tools/sandbox.sh "$ID" -- sh -c "rm -rf /work/run && mkdir -p /work/run && cp /work/impl/rbcumlink.R /work/impl/run_example41.R /work/run/ && cd /work/run && PATH=/work/r/bin:\$PATH Rscript --vanilla run_example41.R /work/run; echo rscript_exit=\$?" > "$E/run-pass2.log" 2>&1
grep -E "VALUE|rscript_exit|Error" "$E/run-pass2.log"
echo "VALUE bias_reduced_po_beta $(grep -o 'VALUE bias_reduced_po_beta [-0-9.]*' "$E/run-pass1.log" | awk '{print $3}')"
