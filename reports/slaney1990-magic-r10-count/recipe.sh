#!/usr/bin/env bash
# Rebuild and rerun Slaney's MaGIC 1.1 R10 benchmark entirely through the sandbox.
set -euo pipefail
ID=slaney1990-magic-r10-count
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCR="/mnt/mishe-scratch/reproducibility-tail/$ID"
cd "$root"

# Fetch only the published Netlib program, guide, macros and bundled data.
tools/sandbox.sh --fetch "$ID" -- bash -lc '
  set -euo pipefail
  rm -rf /work/magic
  wget -q -r -l 3 -np -nH -P /work https://netlib.org/magic/
  curl -fsSL https://netlib.org/magic/magic1.c -o /work/magic/magic1.c
  cd /work/magic
  ln -s magic.u MaGIC.U
  ln -s magic.m4 MaGIC.m4
  ln -s magic.h MaGIC.h
  ln -s magic1.c MaGIC1.c
  ln -s tr.c TR.c
  ln -s makefile Makefile
  find /work/magic -type f -print0 | sort -z | xargs -0 sha256sum > /work/netlib-source-sha256.txt
  { cc --version | head -1; make --version | head -1; m4 --version | head -1; } > /work/toolchain.txt
'
cp "$SCR/netlib-source-sha256.txt" "$E/netlib-source-sha256.txt"
cp "$SCR/toolchain.txt" "$E/toolchain.txt"

# Run the authors' documented dependency and sequential build steps offline, then
# select R, summary TTY output, size limit 10, and generate the benchmark.
tools/sandbox.sh "$ID" -- bash -lc '
  set -euo pipefail
  cd /work/magic
  { make depend && make sequential LOCLIB= MAGLIB=/work/magic/mstuff; } > /work/build.log 2>&1
  printf "%s\n" R i s n j d 10 g "" e | TERM=dumb ./smagic > /work/run.log 2>&1
  cat /work/build.log
  cat /work/run.log
'
cp "$SCR/build.log" "$E/clean-build.log"
cp "$SCR/run.log" "$E/recipe-pass-stdout.txt"
value="$(awk '/Good ones found:/ { v=$NF; seen=1 } END { if (!seen) exit 1; print v }' "$SCR/run.log")"
printf '\nVALUE R10 good matrices generated %s\n' "$value"
