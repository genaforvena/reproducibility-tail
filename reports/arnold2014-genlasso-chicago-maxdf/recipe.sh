#!/usr/bin/env bash
# Rebuild the registered authors' package and repeat the G1 attempt.
# The Chicago application is blocked because its exact inputs/preprocessing are unstated.
set -euo pipefail
ID=arnold2014-genlasso-chicago-maxdf
URL=https://cran.r-project.org/src/contrib/genlasso_1.6.1.tar.gz
SHA=dd2d6b7b17ceef4ef058ef559d658bddb52c2949d9c8401370d56e86c9d7172e
MM=https://micro.mamba.pm/api/micromamba/linux-64/2.10.0
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
cd "$root"

# Fetch only the registered code artifact and pinned environment installer.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail
  rm -rf /work/r-env /work/genlasso
  curl -fLsS '$URL' -o /work/genlasso_1.6.1.tar.gz
  echo '$SHA  /work/genlasso_1.6.1.tar.gz' | sha256sum -c -
  mkdir -p /work/bin
  curl -fLsS '$MM' | tar -xj -C /work/bin --strip-components=1 bin/micromamba
  test \"\$(/work/bin/micromamba --version)\" = 2.10.0
  /work/bin/micromamba create -y -p /work/r-env -c conda-forge 'r-base=4.4.3' 'r-matrix=1.7_6' 'r-igraph=2.3.4'
"

# Compile and load the unmodified package with the fetch network closed.
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail
  tar -xzf /work/genlasso_1.6.1.tar.gz -C /work
  /work/bin/micromamba run -p /work/r-env R CMD INSTALL /work/genlasso_1.6.1.tar.gz
  /work/bin/micromamba run -p /work/r-env Rscript -e '\''library(genlasso); cat("PACKAGE_VERSION", as.character(packageVersion("genlasso")), "\\n")'\''
  echo "BLOCKED: the registered archive contains no Chicago application input or run script; Section 6 leaves claim-sensitive preprocessing unspecified"
'
