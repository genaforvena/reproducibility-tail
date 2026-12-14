#!/usr/bin/env bash
set -euo pipefail
ID=derrac2015-javanpst-sign-pvalue
HERE=$(cd "$(dirname "$0")" && pwd)
cat "$HERE/impl/SignTest.java" | tools/sandbox.sh "$ID" -- sh -c 'cat > /work/SignTest.java'
tools/sandbox.sh "$ID" -- bash -lc 'javac -encoding UTF-8 /work/SignTest.java && java -cp /work SignTest'
