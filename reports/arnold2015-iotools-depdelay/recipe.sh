#!/usr/bin/env bash
# Rebuild the pinned R environment, fetch the registered public data bytes,
# and run the Section 2 reimplementation. All R execution is sandboxed.
set -euo pipefail
ID=arnold2015-iotools-depdelay
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
work="/mnt/mishe-scratch/reproducibility-tail/$ID"
cd "$root"
mkdir -p "$work/data"
cp "$here/impl/fit_airline_ols.R" "$work/fit_airline_ols.R"
cp "$here/evidence/dataverse-data-pins.tsv" "$work/dataverse-data-pins.tsv"

tools/sandbox.sh --fetch "$ID" -- bash -lc '
  set -euo pipefail
  mkdir -p /work/bin /work/data
  if [ ! -x /work/bin/micromamba ]; then
    mkdir -p /work/bin
    curl -fL --retry 2 https://micro.mamba.pm/api/micromamba/linux-64/latest |
      tar -xj -C /work/bin --strip-components=1 bin/micromamba
    chmod +x /work/bin/micromamba
  fi
  if [ ! -x /work/r-env/bin/R ]; then
    /work/bin/micromamba create -y -p /work/r-env -c conda-forge r-base=4.4.3
  fi
  if [ ! -f /work/iotools_0.1-12.tar.gz ]; then
    curl -fL --retry 2 https://cran.r-project.org/src/contrib/Archive/iotools/iotools_0.1-12.tar.gz \
      -o /work/iotools_0.1-12.tar.gz
  fi
  printf "%s  %s\n" \
    9dd635c4268efed6649426347ad24f97fa9d229c55780dc27d0112d4a1cd4cac \
    /work/iotools_0.1-12.tar.gz | sha256sum -c -
  if ! /work/bin/micromamba run -p /work/r-env Rscript -e "packageVersion(\"iotools\")" >/dev/null 2>&1; then
    tar -xzf /work/iotools_0.1-12.tar.gz -C /work
    /work/bin/micromamba run -p /work/r-env R CMD INSTALL /work/iotools
  fi
  tail -n +4 /work/dataverse-data-pins.tsv |
    xargs -P 8 -n 3 bash -c '\''
      set -euo pipefail
      filename="$1"; file_id="$2"; digest="$3"; path="/work/data/$1"
      if printf "%s  %s\\n" "$digest" "$path" | md5sum -c - >/dev/null 2>&1; then exit 0; fi
      if [ -s "$path" ]; then
        curl -C - -fLsS --retry 2 "https://dataverse.harvard.edu/api/access/datafile/$file_id" -o "$path"
      else
        curl -fLsS --retry 2 "https://dataverse.harvard.edu/api/access/datafile/$file_id" -o "$path"
      fi
      printf "%s  %s\\n" "$digest" "$path" | md5sum -c -
    '\'' _
  while read -r filename file_id digest; do
    case "$filename" in ""|\#*) continue ;; esac
    printf "%s  %s\n" "$digest" "/work/data/$filename" | md5sum -c -
  done < /work/dataverse-data-pins.tsv
  /work/bin/micromamba run -p /work/r-env R --version
  /work/bin/micromamba run -p /work/r-env Rscript -e "packageVersion(\"iotools\")"
'

tools/sandbox.sh "$ID" -- bash -lc '
  set -euo pipefail
  /work/bin/micromamba run -p /work/r-env Rscript \
    /work/fit_airline_ols.R /work/data 2>&1 | tee /work/run.log
'
cp "$work/run.log" "$here/evidence/full-run.log"
sha256sum "$work/data"/*.csv.bz2 > "$here/evidence/data-sha256.txt"
