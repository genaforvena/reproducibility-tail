#!/usr/bin/env bash
# Rebuild and rerun the authors' QWalk 1.2 even-cycle example for the Figure 11 claim.
# All paper code runs via tools/sandbox.sh; the host only hashes sources and parses text output.
set -euo pipefail
ID=marquezino2008-qwalk-aeax
SHA=b4ca0c21ede23169d665ce6ca14a4c884581f1314522da5fd24c7a1f6f278647
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E"
cd "$root"

# Fetch only in the network-enabled sandbox and verify the archive bytes.
tools/sandbox.sh --fetch "$ID" -- sh -c 'set -e; curl -fSL --retry 5 --retry-all-errors --retry-delay 2 -H "Accept: application/vnd.mendeley-public-dataset.1+json" -o /work/file.json "https://data.mendeley.com/public-api/datasets/b93c846dhs/files/9f74d692-dd2b-4c67-b634-1608d5a03931?version=1"; URL=$(python3 -c "import json; d=json.load(open(\"/work/file.json\")); print((d.get(\"content_details\") or {}).get(\"download_url\") or d[\"download_url\"])"); curl -fsSL -o /work/qwalk.tar.gz "$URL"; echo "b4ca0c21ede23169d665ce6ca14a4c884581f1314522da5fd24c7a1f6f278647  /work/qwalk.tar.gz" | sha256sum -c -; rm -rf /work/original /work/tree; mkdir -p /work/original /work/tree; tar -xzf /work/qwalk.tar.gz -C /work/original; tar -xzf /work/qwalk.tar.gz -C /work/tree'

# G1: preserve the authors' documented build attempt as shipped.
tools/sandbox.sh "$ID" -- sh -c 'cd /work/original/qwalk-1.2/src && make' > "$E/original-attempt.log" 2>&1 || true

# Pre manifest immediately after unpack; no source or build-file edit is made for the link-order fix.
python3 tools/verify_sources.py manifest "$SCRATCH/tree/qwalk-1.2" > "$SCRATCH/manifest.pre"
# Mid manifest immediately before the build. The only patch is a command-line library order override.
python3 tools/verify_sources.py manifest "$SCRATCH/tree/qwalk-1.2" > "$SCRATCH/manifest.mid"
tools/sandbox.sh "$ID" -- sh -c 'cd /work/tree/qwalk-1.2/src && make LINK="-L../lib -lqwalk -lm"' > "$E/build.log" 2>&1
# Post manifest after the authors' build.
python3 tools/verify_sources.py manifest "$SCRATCH/tree/qwalk-1.2" > "$SCRATCH/manifest.post"
python3 tools/verify_sources.py record --repo . --id "$ID" --pre "$SCRATCH/manifest.pre" --mid "$SCRATCH/manifest.mid" --post "$SCRATCH/manifest.post" --command 'make LINK="-L../lib -lqwalk -lm"' > "$E/patch-record.log" 2>&1

# Run the authors' documented even-cycle input; extract probability at x=28 from its output.
tools/sandbox.sh "$ID" -- sh -c 'cd /work/tree/qwalk-1.2/examples && ../bin/qw1d evencycle.in' > "$E/run.log" 2>&1
cp "$SCRATCH/tree/qwalk-1.2/examples/evencycle.dat" "$E/evencycle.dat"
python3 -I - "$E/evencycle.dat" > "$E/value.txt" <<'PY'
import re, sys
for line in open(sys.argv[1]):
    m = re.match(r"\s*28\s+([0-9.eE+-]+)\s*$", line)
    if m:
        print(f"VALUE QWalk 100-site cycle probability at x=28, T=20000 {float(m.group(1)):.8f}")
        break
else:
    raise SystemExit("could not find x=28 in QWalk output")
PY
cat "$E/value.txt"
