#!/usr/bin/env bash
# Rebuild the registered Cephes archive in the sandbox, then run its asin/sin check.
# The archive's unix.mak requests absent files (first failure: airy.c). The focused
# probe mirrors the target loop in the authors' mtst.c and uses their asin/sin/drand.
set -euo pipefail
ID=moshier1989-cephes-asin-consistency
URL=https://netlib.org/cephes/cmath.tgz
SHA=edd158659ecf529ccc5d5eb22c1ef2792ad9204cd1e6823bf082b3c05b3be421
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
E="$here/evidence"
mkdir -p "$E"
cd "$root"
rm -rf "$SCR"
mkdir -p "$SCR"
cp "$here/impl/asin_probe.c" "$SCR/asin_probe.c"
cp "$here/impl/compat.c" "$SCR/compat.c"

tools/sandbox.sh --fetch "$ID" -- bash -c "set -euo pipefail; cd /work; curl -fL --retry 2 -o cmath.tgz '$URL'; echo '$SHA  cmath.tgz' | sha256sum -c -; mkdir source; tar -xzf cmath.tgz -C source; gcc --version | head -1 > gcc-version.txt; uname -sm > platform.txt; set +e; cd source; make -f unix.mak mtst > /work/original-attempt.log 2>&1; rc=\$?; set -e; echo original_make_exit=\$rc >> /work/original-attempt.log; test \$rc -ne 0; grep -q "airy.o" /work/original-attempt.log"
cp "$SCR/cmath.tgz" "$E/cmath.tgz"
cp "$SCR/original-attempt.log" "$E/original-attempt.log"
cp "$SCR/gcc-version.txt" "$E/gcc-version.txt"
cp "$SCR/platform.txt" "$E/platform.txt"
cp "$SCR/source/mtst.c" "$E/reference-output.txt"

tools/sandbox.sh "$ID" -- bash -c 'set -euo pipefail; cd /work/source; gcc -O2 -Wall -fno-builtin -Disfinite=cephes_isfinite -I. /work/asin_probe.c /work/compat.c asin.c sin.c drand.c setprec.c const.c polevl.c mtherr.c -lm -o /work/asin_probe; /work/asin_probe > /work/pass1.txt; /work/asin_probe > /work/pass1-repeat.txt; cmp /work/pass1.txt /work/pass1-repeat.txt; gcc -O0 -Wall -fno-builtin -Disfinite=cephes_isfinite -I. /work/asin_probe.c /work/compat.c asin.c sin.c drand.c setprec.c const.c polevl.c mtherr.c -lm -o /work/asin_probe-o0; /work/asin_probe-o0 > /work/pass2.txt; cat /work/pass1.txt; sed "s/^VALUE /ALT_VALUE /" /work/pass2.txt; gcc --version | head -1'
cp "$SCR/pass1.txt" "$E/pass1.txt"
cp "$SCR/pass1-repeat.txt" "$E/pass1-repeat.txt"
cp "$SCR/pass2.txt" "$E/pass2.txt"
