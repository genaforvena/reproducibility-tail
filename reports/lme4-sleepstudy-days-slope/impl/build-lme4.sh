#!/usr/bin/env bash
# Patched build of lme4 1.1-7 inside the sandbox (runs as /work/impl/build-lme4.sh).
# Basis: patched. Every edit below is either a build/compat fix or a rename forced by
# Matrix >= 1.7 (rBind is .Defunct). None changes the model formula, the data or the
# estimation code path that Sec. 1.2-1.3 of arXiv:1406.5823v1 describes.
set -euo pipefail
rm -rf /work/src /work/rlib && mkdir -p /work/src /work/rlib
tar -xzf /work/lme4_1.1-7.tar.gz -C /work/src
# Patch 1 (compile): RcppEigen's CHOLMOD wrapper is not included by lme4CholmodDecomposition.h; add it and map the cholmod_* names to R_MATRIX_CHOLMOD.
sed -i "s|#include <RcppEigen.h>|#include <RcppEigen.h>\n#include <RcppEigenCholmod.h>|" /work/src/lme4/src/lme4CholmodDecomposition.h
sed -i "s|#include <RcppEigenCholmod.h>|#include <RcppEigenCholmod.h>\n#define cholmod_solve R_MATRIX_CHOLMOD(solve)\n#define cholmod_free_dense R_MATRIX_CHOLMOD(free_dense)\n#define cholmod_factorize_p R_MATRIX_CHOLMOD(factorize_p)|" /work/src/lme4/src/lme4CholmodDecomposition.h
# Patch 2 (compile): PI is not defined in this C++ unit; use M_PI from math.h.
sed -i "s/\\bPI\\b/M_PI/g" /work/src/lme4/src/*.cpp /work/src/lme4/src/*.h
# Patch 3 (link): Matrix >= 1.6 keeps its cholmod entry points as stubs in Matrix/stubs.c, which lme4 does not compile.
printf '#include "/work/r-env/lib/R/library/Matrix/include/Matrix/stubs.c"\n' > /work/src/lme4/src/matrix_stubs.c
# Patch 4 (runtime): Matrix 1.7 made rBind defunct; lme4 calls it through do.call(rBind, ...) and do.call("rBind", ...). Use base rbind, which dispatches to Matrix's sparse methods.
sed -i "s/do.call(rBind, /do.call(rbind, /g; s/do.call(rBind,/do.call(rbind,/g; s/do.call(\"rBind\",/do.call(\"rbind\",/g" /work/src/lme4/R/*.R
if grep -n "rBind" /work/src/lme4/R/*.R; then echo "rBind call sites remain" >&2; fi
# Patch 5 (compile): RcppEigenCholmod.h includes <Matrix.h>, which lives in Matrix's installed include dir; add it as a package-level PKG_CPPFLAGS (an added build file, not a source edit).
printf 'PKG_CPPFLAGS = -I/work/r-env/lib/R/library/Matrix/include\n' > /work/src/lme4/src/Makevars
/work/r-env/bin/R CMD INSTALL -l /work/rlib --no-test-load /work/src/lme4
