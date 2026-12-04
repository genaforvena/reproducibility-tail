#!/usr/bin/env bash
# Recheck the registered author artifact and preserve the blocked disposition.
set -euo pipefail
ID=sabato2012-gbp-rll-capacity-300
URL=https://arxiv.org/src/1101.3214v2
SHA=c0e75b6ee13dd8b7c8f65760a42ad070855d551a246e90c2be274eacce3d41cc
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
cd "$root"
tools/sandbox.sh --fetch "$ID" -- bash -lc "cd /work && curl -fL --retry 2 -o sabato-src.tar.gz '$URL' && echo '$SHA  sabato-src.tar.gz' | sha256sum -c - && tar -tzf sabato-src.tar.gz"
printf '%s\n' 'BLOCKED: registered manuscript provides no executable artifact and does not specify the GBP updates or convergence settings needed to reproduce the width-300 estimate; no VALUE emitted.'
