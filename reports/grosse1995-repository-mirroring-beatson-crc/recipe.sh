#!/usr/bin/env bash
# Fetch the registered Netlib utility and its named public input, then run the
# authors' standalone POSIX checksum driver in a network-disabled sandbox.
set -euo pipefail
ID=grosse1995-repository-mirroring-beatson-crc
SRC_URL=https://www.netlib.org/crc/crc.c
DATA_URL=https://www.netlib.org/a/beatson
SRC_SHA=ffe035490c2a1dc19e7c2d6f847316a31cf07785851e741546d8cc5d1a5b841d
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
mkdir -p "$E"
exec > >(tee "$E/recipe-run.log") 2>&1

rm -rf "$SCR"
mkdir -p "$SCR/src" "$SCR/data/a"
echo '== fetch and verify the registered source and paper-named public input'
tools/sandbox.sh --fetch "$ID" -- bash -c "set -euo pipefail
  curl -fsSL '$SRC_URL' -o /work/src/crc.c
  printf '%s  %s\\n' '$SRC_SHA' /work/src/crc.c | sha256sum -c -
  curl -R -fsSL -D /work/data/beatson.headers '$DATA_URL' -o /work/data/a/beatson
  test \"\$(wc -c < /work/data/a/beatson)\" -eq 21424
  sha256sum /work/data/a/beatson
  wc -c /work/data/a/beatson
  cat /work/data/beatson.headers
" > "$E/fetch.log" 2>&1
cat "$E/fetch.log"

echo "== compile the authors' standalone driver and compute the registered file checksum"
tools/sandbox.sh "$ID" -- bash -c 'set -euo pipefail
  cd /work
  cc --version | head -1
  cc -DSTANDALONE -std=gnu89 -O2 src/crc.c -o crc
  cd data
  printf "a/beatson\\n" | ../crc
' > "$E/run.log" 2>&1
cat "$E/run.log"
hex="$(awk '$1 == "a/beatson" { print $4 }' "$E/run.log")"
test -n "$hex"
value="$((16#$hex))"
test "$value" -eq 3266415025
printf 'VALUE CRC-32 of a/beatson %s\n' "$value" | tee "$E/values.txt"
