#!/usr/bin/env bash
# Rebuilds the t(3) scan for pfeuffer-serang2015-maxconv-t3-min. Not the authors' code; a Python reimplementation of the
# closed form printed in arXiv:1505.07519v2 (eq. before Table 1). The script runs only inside tools/sandbox.sh (no network).
# Output: evidence/scan-output.txt. The registered value (0.935537) is not printed as a VALUE line: this is a blocked record.
set -uo pipefail
ID=pfeuffer-serang2015-maxconv-t3-min
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E" "$SCR"
cd "$root"
cp "$here/impl/t3_scan.py" "$SCR/t3_scan.py"
tools/sandbox.sh "$ID" -- python3 -I /work/t3_scan.py > "$E/scan-output.txt" 2>&1
echo "scan_exit=$?" >> "$E/scan-output.txt"
cat "$E/scan-output.txt"
