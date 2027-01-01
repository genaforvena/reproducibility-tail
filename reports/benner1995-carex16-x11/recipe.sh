#!/usr/bin/env bash
set -euo pipefail
ID=benner1995-carex16-x11
URL=https://www.netlib.org/control/carex_f.tgz
SHA=df5738c41dadd173fbf28dd3323bada65824cb783eaa4baae38ec864f7532e44
MM_SHA=ac4e93e4e20c41525042e7c789efc6a3a615a954dfed52afebe83ddafe4199ad  # micromamba 2.10.0 (latest, fetched 2027-01-01); was 9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b, no longer served by latest
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
cd "$root"
mkdir -p "$E"
exec > >(tee "$E/recipe-run.log") 2>&1
rm -rf "$SCRATCH"
mkdir -p "$SCRATCH"
echo "== fetch archive, verify registration, unpack; install explicit conda-forge Linux-64 environment"
cat "$E/env-linux-64.lock" | tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; cd /work; curl -fsSL -o carex_f.tgz '$URL'; echo '$SHA  carex_f.tgz' | sha256sum -c -; tar -xzf carex_f.tgz; curl -fsSL -o mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; echo '$MM_SHA  mm.tar.bz2' | sha256sum -c -; tar -xjf mm.tar.bz2 -C /work bin/micromamba; cat > /work/env.lock; /work/bin/micromamba create -y -q -p /work/env -f /work/env.lock"
echo "== source manifest pre (immediately after unpack, before any build setup)"
python3 tools/verify_sources.py manifest "$SCRATCH/carex_f" > "$E/manifest.pre"
echo "== build setup: f77 alias in scratch tool-bin; no author source or build configuration changed"
tools/sandbox.sh "$ID" -- sh -c 'mkdir -p /work/tool-bin && ln -sf /work/env/bin/x86_64-conda-linux-gnu-gfortran /work/tool-bin/f77'
echo "== source manifest mid (after setup, immediately before build)"
python3 tools/verify_sources.py manifest "$SCRATCH/carex_f" > "$E/manifest.mid"
echo "== authors' Makefile build with compiler compatibility flags and pinned BLAS/LAPACK paths"
tools/sandbox.sh "$ID" -- sh -c 'export PATH=/work/tool-bin:/work/env/bin:$PATH; cd /work/carex_f/EXAMPLES; make example FFLAGS="-O2 -fallow-argument-mismatch" BLAS=/work/env/lib/libblas.so LAPACK=/work/env/lib/liblapack.so' > "$E/build.log" 2>&1
cat "$E/build.log"
echo "== source manifest post (after build)"
python3 tools/verify_sources.py manifest "$SCRATCH/carex_f" > "$E/manifest.post"
echo "== pass 1: authors' input and executable"
tools/sandbox.sh "$ID" -- sh -c 'cd /work/carex_f/EXAMPLES && ./carex < carex16.d' > "$E/pass1-stdout.txt"
echo "== pass 2: repeat the deterministic sample with the same clean build"
tools/sandbox.sh "$ID" -- sh -c 'cd /work/carex_f/EXAMPLES && ./carex < carex16.d' > "$E/pass2-stdout.txt"
python3 -I - "$E/pass1-stdout.txt" "$E/pass2-stdout.txt" <<'PY'
import re, sys

def first_x11(path):
    text = open(path, encoding="utf-8").read()
    block = text.split("The solution matrix X is", 1)[1]
    return float(block.splitlines()[1].split()[0])
a, b = first_x11(sys.argv[1]), first_x11(sys.argv[2])
assert a == b, (a, b)
print(f"pass1={a:.4f} pass2={b:.4f}")
print(f"VALUE CARE example 16 X(1,1) {a:.4f}")
PY
echo "== done; scratch kept at $SCRATCH"
