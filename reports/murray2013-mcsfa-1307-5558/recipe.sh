#!/usr/bin/env bash
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
id=murray2013-mcsfa-1307-5558
"$repo/tools/sandbox.sh" --fetch "$id" -- bash -lc '
  curl -fL https://arxiv.org/src/1307.5558v3 -o /work/arxiv-source.tar
  curl -fL https://schlieplab.org/Static/Supplements/CompCancer/Affymetrix/chowdary-2006/chowdary-2006_database.txt -o /work/chowdary.txt
  printf "%s  %s\n" dd476f1e048d4457523549b473dc63e222c6e3f8905fbb25c77a1b8feea333d4 /work/arxiv-source.tar | sha256sum -c -
  printf "%s  %s\n" b7649c2b6b18326feaa1d8e25dff36ae61ee24e5d3ff4e8c62e7c68062a18949 /work/chowdary.txt | sha256sum -c -
  tar -tf /work/arxiv-source.tar
'
printf '%s\n' 'BLOCKED: the paper does not specify the remaining initial parameter construction or the Aitken stopping threshold; no BIC was produced.'
