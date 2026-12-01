#!/usr/bin/env bash
set -euo pipefail
ID=wenzien1995-fhi93g0-adae
URL=https://cpc.cs.qub.ac.uk/summaries/ADAE.html
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$here/evidence"
rm -rf "$SCR"
cd "$root"
set +e
tools/sandbox.sh --fetch "$ID" -- bash -lc 'set +e; curl -L --connect-timeout 15 --max-time 45 -sS -o /work/ADAE.html -w "HTTP=%{http_code} bytes=%{size_download} final=%{url_effective}\\n" https://cpc.cs.qub.ac.uk/summaries/ADAE.html; rc=$?; echo "curl_exit=$rc"; if [ "$rc" -ne 0 ]; then echo "BLOCKED: CPC source endpoint could not be fetched; no numerical value produced"; exit 0; fi; echo "SOURCE_FETCHED: inspect archive before any run"; exit 0' 2>&1 | tee "$here/evidence/recipe-run.log"
