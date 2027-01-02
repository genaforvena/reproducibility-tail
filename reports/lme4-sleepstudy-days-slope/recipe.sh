#!/usr/bin/env bash
# Rebuilds and reruns the registered claim for lme4-sleepstudy-days-slope
# (Bates, Mächler, Bolker, Walker, arXiv:1406.5823v1, Sec. 1.2-1.3: fm1 fixed-effect Days slope, 10.47 ms/day).
# All fetching and all execution of the package's code go through tools/sandbox.sh.
#
# Fetch:   micromamba (conda-forge) builds /work/r-env with R 4.4.3 and the pins in evidence/env-pins.txt
#          when absent; CRAN archive tarballs for lme4 1.1-7 and RcppEigen 0.3.3.9.4 are sha256-checked.
# G1:      the authors' unmodified lme4 1.1-7 is built first; it fails to compile (evidence/original-attempt-*.log).
# Patch:   impl/build-lme4.sh applies four build/compat edits (see its header); basis: patched.
# Claim:   fixed-effect Days coefficient of lmer(Reaction ~ Days + (Days | Subject), sleepstudy), registered 10.47 +/- 0.01.
set -uo pipefail
ID=lme4-sleepstudy-days-slope
LME4_URL=https://cran.r-project.org/src/contrib/Archive/lme4/lme4_1.1-7.tar.gz
LME4_SHA=d7eb99783f96fe68dd7d23eef6a007e1511b365cb450569be07eaaab73a23b6d
RCPPEIGEN_URL=https://cran.r-project.org/src/contrib/Archive/RcppEigen/RcppEigen_0.3.3.9.4.tar.gz
RCPPEIGEN_SHA=41eabb8d034ffae0fcfcf23ca92b8f0fba5aec8f1ba108d922e19db7e10d5fb9
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: toolchain (micromamba, conda-forge) and CRAN archive tarballs, sha256 checked"
tools/sandbox.sh --fetch "$ID" -- bash -c "set -e; \
  test -x /work/r-env/bin/R || { \
    mkdir -p /work/mm && curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest && \
    tar -xjf /work/mm.tar.bz2 -C /work/mm bin/micromamba && \
    /work/mm/bin/micromamba create -y -r /work/mm/root -p /work/r-env -c conda-forge --override-channels \
      r-base=4.4.3 r-matrix=1.7_6 r-rcpp=1.1.2 r-rcppeigen r-minqa r-nloptr r-boot r-mass r-nlme r-lattice \
      gxx_linux-64 gcc_linux-64 gfortran_linux-64 make; }; \
  test -s /work/lme4_1.1-7.tar.gz || curl -fsSL -o /work/lme4_1.1-7.tar.gz '$LME4_URL'; \
  echo '$LME4_SHA  /work/lme4_1.1-7.tar.gz' | sha256sum -c - ; \
  test -s /work/RcppEigen_0.3.3.9.4.tar.gz || curl -fsSL -o /work/RcppEigen_0.3.3.9.4.tar.gz '$RCPPEIGEN_URL'; \
  echo '$RCPPEIGEN_SHA  /work/RcppEigen_0.3.3.9.4.tar.gz' | sha256sum -c - ; \
  export PATH=/work/r-env/bin:\$PATH; /work/r-env/bin/R CMD INSTALL -l /work/r-env/lib/R/library /work/RcppEigen_0.3.3.9.4.tar.gz >/work/rcppeigen-install.log 2>&1; \
  /work/r-env/bin/R --version | head -1" > "$E/fetch.log" 2>&1 || { echo "fetch step failed (see $E/fetch.log)"; exit 1; }
cat "$E/fetch.log"

echo "== G1 original attempt: the unmodified authors' lme4 1.1-7 source"
tools/sandbox.sh "$ID" -- bash -c 'set -u; export PATH=/work/r-env/bin:$PATH; rm -rf /work/orig /work/rlib-orig; mkdir -p /work/orig /work/rlib-orig; \
  tar -xzf /work/lme4_1.1-7.tar.gz -C /work/orig; \
  /work/r-env/bin/R CMD INSTALL -l /work/rlib-orig /work/orig/lme4; echo INSTALL_EXIT=$?' > "$E/original-attempt-$(date -u +%Y-%m-%dT%H%MZ).log" 2>&1
for f in "$E"/original-attempt-*.log; do tail -n 3 "$f"; done

echo "== patched build (impl/build-lme4.sh, basis patched)"
mkdir -p "$SCR/impl" && cp "$here/impl/build-lme4.sh" "$here/impl/fit.R" "$SCR/impl/" || exit 1
tools/sandbox.sh "$ID" -- bash -c 'export PATH=/work/r-env/bin:$PATH; bash /work/impl/build-lme4.sh' > "$E/patched-build.log" 2>&1; rc=$?
tail -3 "$E/patched-build.log"; [ $rc -eq 0 ] || { echo "patched build failed rc=$rc"; exit 1; }

echo "== run the registered model (fit.R) inside the sandbox"
tools/sandbox.sh "$ID" -- bash -c '/work/r-env/bin/Rscript /work/impl/fit.R' > "$E/run-pass1-fit.log" 2>&1
cat "$E/run-pass1-fit.log"
grep -q '^VALUE days_slope ' "$E/run-pass1-fit.log" || { echo "no VALUE line"; exit 1; }
