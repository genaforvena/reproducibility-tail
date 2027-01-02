#!/usr/bin/env bash
# Rebuilds and reruns the rerun record for hirose2012-msgps-diabetes-lasso-table7 (Hirose, Tateishi and Konishi 2012,
# arXiv:1109.2411, Section 4.2, Table 7 lasso row). Everything that runs the authors' code goes through tools/sandbox.sh.
# The host only reads the fit script and prints its VALUE lines.
#
# Fetch (inside the sandbox, network only here): CRAN msgps_1.3.5.tar.gz (sha256 pinned below), CRAN lars_1.3.tar.gz,
# micromamba and conda-forge r-base (R 4.6.2) into /work/R if absent. msgps and lars are installed into /work/rlib.
# Run: impl/fit-lasso-cp.R (ours, reads the lars diabetes data, computes tau2 from the full OLS model per the paper's text,
# calls the package's msgps() and coef(..., criterion = "Cp")). Nothing in the package source is edited.
set -uo pipefail
ID=hirose2012-msgps-diabetes-lasso-table7
MSGPS_URL=https://cran.r-project.org/src/contrib/msgps_1.3.5.tar.gz
MSGPS_SHA=2eda002d55ae47a544de2ed63e2853e1a17c7fae865e954deb796edbc27573bd
LARS_URL=https://cran.r-project.org/src/contrib/lars_1.3.tar.gz
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E"
cd "$root"
exec > >(tee "$LOG") 2>&1

SRC="$(cat "$root/reports/$ID/impl/fit-lasso-cp.R")"

echo "== fetch: msgps 1.3.5 (sha256 checked), lars 1.3, micromamba, R (conda-forge) into /work/R if missing"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; mkdir -p /work/tree /work/bin /work/rlib; cd /work; \
  test -f msgps.tar.gz || curl -fsSL -o msgps.tar.gz '$MSGPS_URL'; echo '$MSGPS_SHA  msgps.tar.gz' | sha256sum -c -; \
  test -f lars.tar.gz || curl -fsSL -o lars.tar.gz '$LARS_URL'; \
  test -x /work/R/bin/R || { curl -fsSL -o mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; tar -xjf mm.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/R -c conda-forge r-base; }; \
  /work/R/bin/R --version | head -1; \
  rm -rf /work/tree/msgps /work/tree/lars && tar -xzf msgps.tar.gz -C /work/tree && tar -xzf lars.tar.gz -C /work/tree; \
  export PATH=/work/R/bin:\$PATH; R CMD INSTALL -l /work/rlib /work/tree/msgps >/dev/null 2>&1 && R CMD INSTALL -l /work/rlib /work/tree/lars >/dev/null 2>&1; \
  R_LIBS_USER=/work/rlib Rscript -e 'cat(\"msgps\", as.character(packageVersion(\"msgps\")), \"lars\", as.character(packageVersion(\"lars\")), \"\\n\")'" > "$E/fetch.log" 2>&1 || { echo "FETCH-FAILED"; cat "$E/fetch.log"; exit 1; }
cat "$E/fetch.log"

echo "== run: the lasso Cp fit (impl/fit-lasso-cp.R), one VALUE line per claimed coefficient"
tools/sandbox.sh "$ID" -- sh -c "export PATH=/work/R/bin:\$PATH R_LIBS_USER=/work/rlib; Rscript -e \"\$1\"" _ "$SRC" > "$E/run.log" 2>&1
echo "run_exit=$?"
cat "$E/run.log"
