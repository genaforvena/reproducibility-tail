#!/usr/bin/env bash
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
ID=thomas1978-imug-aaaj
URL=https://data.mendeley.com/public-files/datasets/8rvjnn7k45/files/03514178-f5cf-4e67-83b7-96b29a4b6f22/file_downloaded
EXPECTED=5c5a7b2e5ffb468bc82df18522a72bec1fa06798ece21f30cae622644a303c5b
"$repo/tools/sandbox.sh" --fetch "$ID" -- bash -lc 'curl -fL --retry 2 -o aaaj_v1_0.gz "$1" && echo "$2  aaaj_v1_0.gz" | sha256sum -c - && gzip -dc aaaj_v1_0.gz > aaaj && test -s aaaj && ! command -v basicplus && ! command -v decbasic && echo "BLOCKED: BASIC-PLUS runtime unavailable in sandbox"' _ "$URL" "$EXPECTED"
