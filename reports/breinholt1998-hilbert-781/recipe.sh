#!/usr/bin/env bash
# Rebuilds and reruns breinholt1998-hilbert-781: Netlib TOMS 781 (Breinholt, Schierz & Krueger 1998), the
# recursive Hilbert curve generator src.c, input data (width 16, resolution 1). Registered values: coordinate
# count 256, sums of x and y 1920, points 128 and 129 (1-based). Everything that runs code goes through tools/sandbox.sh.
# Basis: patched (build-only). The source does not link without -lm (log10); -lm is a link flag, no source edited.
set -uo pipefail
ID=breinholt1998-hilbert-781
URL=https://netlib.org/toms/781.gz
SHA=169bd8ff5244adecfb3c234aeddc660796a54a3e91af72d4c639d616f5ca8c7b
RES_SHA=44b15bfa7e6089afa6843860099fdb762b897a4b30e1248703b2cf5ca4a271c3
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
I="$root/reports/$ID/impl"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
cd "$root"
mkdir -p "$E"
exec > >(tee "$E/recipe-run.log") 2>&1
rm -rf "$SCRATCH"
mkdir -p "$SCRATCH/impl" && cp "$I/extract_shar.py" "$SCRATCH/impl/"

echo "== fetch archive, check sha256, extract shar members as text (no execution)"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; cd /work; mkdir -p src; curl -fsSL -o 781.gz '$URL'; echo '$SHA  781.gz' | sha256sum -c -; gunzip -c 781.gz > 781.txt; python3 -I /work/impl/extract_shar.py /work/781.txt /work/src; echo '$RES_SHA  src/Res' | sha256sum -c -; cat src/data" > "$E/fetch.log" 2>&1 || { echo "FETCH-FAILED"; cat "$E/fetch.log"; exit 1; }
cat "$E/fetch.log"

echo "== G1 original attempt: authors' source, no flag changes (expected to fail at link)"
tools/sandbox.sh "$ID" -- sh -c 'mkdir -p /work/build && cd /work/src && gcc -O0 -o /work/build/orig src.c' > "$E/original-attempt.log" 2>&1
echo "original_attempt_rc=$?"
cat "$E/original-attempt.log"

echo "== source manifest pre (after unpack, before any patch)"
python3 tools/verify_sources.py manifest "$SCRATCH/src" > "$E/manifest.pre"
echo "== patch step: none to sources; the build adds -lm (a link flag)"
echo "== source manifest mid (immediately before the build)"
python3 tools/verify_sources.py manifest "$SCRATCH/src" > "$E/manifest.mid"
echo "== build with the authors' source"
tools/sandbox.sh "$ID" -- sh -c 'cd /work/src && gcc -O0 -o /work/build/hilbert src.c -lm' > "$E/build.log" 2>&1
echo "build_rc=$?"
cat "$E/build.log"
echo "== source manifest post (after build)"
python3 tools/verify_sources.py manifest "$SCRATCH/src" > "$E/manifest.post"
python3 tools/verify_sources.py record --repo . --id "$ID" --pre "$E/manifest.pre" --mid "$E/manifest.mid" --post "$E/manifest.post" --command 'gcc -O0 -o /work/build/hilbert src.c -lm' > "$E/verify-record.log" 2>&1
echo "verify_record_rc=$?"

echo "== pass 1 and pass 2: deterministic run on the authors' input"
tools/sandbox.sh "$ID" -- sh -c 'cd /work/src && /work/build/hilbert < data' > "$E/pass1-stdout.txt" 2> "$E/pass1-stderr.txt"
tools/sandbox.sh "$ID" -- sh -c 'cd /work/src && /work/build/hilbert < data' > "$E/pass2-stdout.txt" 2> "$E/pass2-stderr.txt"
cmp "$E/pass1-stdout.txt" "$E/pass2-stdout.txt" && echo "passes identical"
echo "== compare to the shipped Res transcript (archive member, sha checked above)"
tools/sandbox.sh "$ID" -- sh -c 'cd /work/src && cmp /work/src/Res /dev/stdin' < "$E/pass1-stdout.txt" > "$E/res-compare.txt" 2>&1
echo "res_cmp_rc=$?"
python3 -I - "$E/pass1-stdout.txt" "$SCRATCH/src/Res" <<'PY'
import sys
def coords(path):
    return [tuple(map(int, l.split(","))) for l in open(path, encoding="latin-1") if l.strip() and l.count(",") == 1 and all(p.strip().isdigit() for p in l.strip().split(","))]
ours = coords(sys.argv[1])
ref = coords(sys.argv[2])
assert ours == ref, (len(ours), len(ref))
print(f"coordinate pairs ours={len(ours)} shipped={len(ref)} identical")
print(f"VALUE Hilbert coordinate count {len(ours)}")
print(f"VALUE Hilbert sum of x {sum(x for x, _ in ours)}")
print(f"VALUE Hilbert sum of y {sum(y for _, y in ours)}")
print(f"VALUE Hilbert point 128 x {ours[127][0]}")
print(f"VALUE Hilbert point 128 y {ours[127][1]}")
print(f"VALUE Hilbert point 129 x {ours[128][0]}")
print(f"VALUE Hilbert point 129 y {ours[128][1]}")
PY
echo "== done; scratch kept at $SCRATCH"
