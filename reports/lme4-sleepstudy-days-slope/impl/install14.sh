set -euo pipefail
rm -rf /work/src && mkdir -p /work/src && tar -xzf /work/lme4_1.1-7.tar.gz -C /work/src
sed -i "s|#include <RcppEigen.h>|#include <RcppEigen.h>\n#include <RcppEigenCholmod.h>|" /work/src/lme4/src/lme4CholmodDecomposition.h
sed -i "s|#include <RcppEigenCholmod.h>|#include <RcppEigenCholmod.h>\n#define cholmod_solve R_MATRIX_CHOLMOD(solve)\n#define cholmod_free_dense R_MATRIX_CHOLMOD(free_dense)\n#define cholmod_factorize_p R_MATRIX_CHOLMOD(factorize_p)|" /work/src/lme4/src/lme4CholmodDecomposition.h
grep -n "R_MATRIX_CHOLMOD" /work/src/lme4/src/lme4CholmodDecomposition.h
sed -i "s/\\bPI\\b/M_PI/g" /work/src/lme4/src/*.cpp /work/src/lme4/src/*.h
# Patch (basis: patched): Matrix >= 1.6 exports its cholmod entry points as stubs in Matrix/stubs.c, which lme4 does not compile, so lme4.so has undefined M_cholmod_* symbols. Compile Matrix's own stubs into the package.
printf '#include "/work/r-env/lib/R/library/Matrix/include/Matrix/stubs.c"\n' > /work/src/lme4/src/matrix_stubs.c
# Patch (basis: patched): Matrix 1.7 made its rBind defunct (.Defunct "rbind"); lme4 1.1-7 mkReTrms calls do.call(rBind, ...). Use base rbind, which dispatches to Matrix's sparse methods.
sed -i "s/do.call(rBind, /do.call(rbind, /g" /work/src/lme4/R/*.R
grep -n "do.call(rbind" /work/src/lme4/R/*.R
/work/r-env/bin/R CMD INSTALL -l /work/rlib --no-test-load /work/src/lme4
