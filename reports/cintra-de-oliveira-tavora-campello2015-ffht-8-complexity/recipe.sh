#!/usr/bin/env bash
set -euo pipefail
ID=cintra-de-oliveira-tavora-campello2015-ffht-8-complexity
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCRATCH="/mnt/mishe-scratch/reproducibility-tail/$ID"
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E" "$SCRATCH"
cd "$root"
exec > >(tee "$LOG") 2>&1

printf 'Runtime: '
python3 --version
printf 'Implementation basis: paper §3.3, equations and matrix for the 8-point FFHT; no external dependencies.\n'
cp "$here/impl/ffht.py" "$SCRATCH/ffht.py"
cp "$here/impl/crosscheck.py" "$SCRATCH/crosscheck.py"

echo '== pass 1: instrumented fast decomposition and direct matrix cross-check in sandbox'
tools/sandbox.sh "$ID" -- bash -lc 'python3 --version; python3 /work/ffht.py; python3 /work/crosscheck.py' > "$E/pass1.log" 2>&1
cat "$E/pass1.log"
echo '== pass 2: fresh process, same pinned implementation in sandbox'
tools/sandbox.sh "$ID" -- bash -lc 'python3 /work/ffht.py; python3 /work/crosscheck.py' > "$E/pass2.log" 2>&1
cat "$E/pass2.log"

grep -F 'VALUE Total arithmetic operations for proposed 8-point FFHT 24' "$E/pass1.log"
grep -F 'VALUE Total arithmetic operations for proposed 8-point FFHT 24' "$E/pass2.log"
grep -F 'CROSSCHECK pass:' "$E/pass1.log"
grep -F 'CROSSCHECK pass:' "$E/pass2.log"
