#!/usr/bin/env bash
# Rebuild and rerun Charlotte Froese Fischer's HF86 oxygen 3P paper test.
# The CPC AATK archive is a gzip-compressed source listing. Its raw listing fails
# compilation because the two title lines and the VAX commands/test transcript are
# not Fortran. The exact source is one contiguous range, lines 3-4148; no statement
# is edited. The test input follows Table 2, case 1 (pp. 358-359); the output is
# printed in Table 3 (pp. 360-363) and the test listing (p. 365).
set -euo pipefail
ID=froese-fischer1987-hf86-o3p
URL=https://data.mendeley.com/public-api/zip/cgp65hn6hn/download/1
ARCHIVE_SHA=21e6c9144e1213a10ff7cc7e23f662cc9f80b08ed2ab444db29eb99281ab901a
MM_SHA=9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b
EXPECT=-74.80939845
TOL=0.0000001
NAME='O 3P non-relativistic total energy (hartree)'
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E" "$SCR"
cd "$root"

cp "$E/compiler-lock.txt" "$SCR/compiler-lock.txt"

echo '== fetch and verify the CPC archive; install the pinned GNU Fortran environment inside the sandbox'
tools/sandbox.sh --fetch "$ID" -- sh -c "set -eu; rm -rf /work/source /work/bin /work/mamba /work/fortran /work/run1 /work/run2; mkdir -p /work/source /work/bin; curl -fLsS --retry 2 --connect-timeout 20 --max-time 120 -o /work/wrapper.zip '$URL'; python3 -c 'import zipfile; z=zipfile.ZipFile(\"/work/wrapper.zip\"); names=[n for n in z.namelist() if n.endswith(\"aatk_v1_0.gz\")]; assert len(names)==1; data=z.read(names[0]); open(\"/work/aatk_v1_0.gz\",\"wb\").write(data)'; echo '$ARCHIVE_SHA  /work/aatk_v1_0.gz' | sha256sum -c -; gzip -dc /work/aatk_v1_0.gz > /work/source/aatk.f; curl -fLsS --retry 2 --connect-timeout 20 --max-time 120 -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/2.10.0; echo '$MM_SHA  /work/mm.tar.bz2' | sha256sum -c -; tar -xjf /work/mm.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/fortran -f /work/compiler-lock.txt; MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba run -p /work/fortran x86_64-conda-linux-gnu-gfortran --version | head -n 1" > "$E/fetch-and-toolchain.log" 2>&1
cat "$E/fetch-and-toolchain.log"

printf 'O,3P,8.\n  1s  2s\n2p(4)\nall\ny\ny\ny\n4\n  2p\n6\nn\n' > "$SCR/input.txt"
cp "$SCR/input.txt" "$E/paper-session-input.txt"
printf '%s\n' 'Paper input source: Table 2, case 1 (pp. 358-359); label record uses two leading spaces as FORMAT(1X,A3) requires.' > "$E/input-source.txt"

echo '== pre manifest: decompressed authors\x27 listing before any patch'
python3 tools/verify_sources.py manifest "$SCR/source" > "$SCR/manifest.pre"

# G1: compile the listing exactly as downloaded/unpacked. It is expected to fail.
echo '== original attempt (G1): compile the authors\x27 listing as shipped'
set +e
tools/sandbox.sh "$ID" -- sh -c 'cd /work/source; MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba run -p /work/fortran x86_64-conda-linux-gnu-gfortran -std=legacy -ffixed-line-length-72 -o as-shipped aatk.f' > "$E/original-attempt-compile.log" 2>&1
original_rc=$?
set -e
printf 'compile_exit=%s\n' "$original_rc" >> "$E/original-attempt-compile.log"

# Patch by copying the one contiguous Fortran source range, unchanged.
tools/sandbox.sh "$ID" -- sh -c "cd /work/source && sed -n '3,4148p' aatk.f > hf86.f"
python3 tools/verify_sources.py manifest "$SCR/source" > "$SCR/manifest.mid"

# These are the exact build commands recorded in patch.build_commands.
BUILD='MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba run -p /work/fortran x86_64-conda-linux-gnu-gfortran -std=legacy -ffixed-line-length-72 -o hf86 hf86.f'
echo '== build extracted source (authors\x27 statements unchanged)'
tools/sandbox.sh "$ID" -- sh -c "cd /work/source && $BUILD" > "$E/build.log" 2>&1

python3 tools/verify_sources.py manifest "$SCR/source" > "$SCR/manifest.post"

# Run twice in clean working directories, using the paper\x27s full interactive input.
echo '== two clean runs of the paper test session'
for pass in 1 2; do
  tools/sandbox.sh "$ID" -- sh -c "set -eu; rm -rf /work/run$pass; mkdir -p /work/run$pass; cp /work/input.txt /work/run$pass/input.txt; cd /work/run$pass; /work/source/hf86 < input.txt > stdout.log 2> stderr.log; cp HF.LOG hf.log"
done
cp "$SCR/run1/hf.log" "$E/pass1-HF.LOG"
cp "$SCR/run2/hf.log" "$E/pass2-HF.LOG"
cp "$SCR/run1/stdout.log" "$E/pass1-stdout.txt"
cp "$SCR/run2/stdout.log" "$E/pass2-stdout.txt"
cp "$SCR/run1/stderr.log" "$E/pass1-stderr.txt"
cp "$SCR/run2/stderr.log" "$E/pass2-stderr.txt"
cp "$SCR/source/aatk.f" "$E/decompressed-source-listing.f"
cp "$SCR/source/hf86.f" "$E/extracted-source.f"
cp "$SCR/manifest.pre" "$E/manifest.pre"
cp "$SCR/manifest.mid" "$E/manifest.mid"
cp "$SCR/manifest.post" "$E/manifest.post"
cp "$SCR/compiler-lock.txt" "$E/compiler-lock-used.txt"
cp "$SCR/mm.tar.bz2" "$E/micromamba-2.10.0.tar.bz2"
printf '%s\n' "$BUILD" > "$E/build-command.txt"
sha256sum "$SCR/aatk_v1_0.gz" "$SCR/source/aatk.f" "$SCR/source/hf86.f" "$SCR/input.txt" "$SCR/run1/hf.log" "$SCR/run2/hf.log" "$E/compiler-lock.txt" "$SCR/mm.tar.bz2" > "$E/sha256sums.txt"

python3 -I - "$SCR/run1/hf.log" "$SCR/run2/hf.log" "$EXPECT" "$TOL" "$NAME" <<'PY' | tee "$E/values.txt"
import re, sys
paths, expected, tolerance, name = sys.argv[1:3], float(sys.argv[3]), float(sys.argv[4]), sys.argv[5]
values = []
for path in paths:
    text = open(path, encoding="utf-8").read()
    m = re.search(r"Non-Relativistic\s+([-+]?\d+\.\d+)", text)
    if not m:
        raise SystemExit(f"missing non-relativistic total energy in {path}")
    value = float(m.group(1))
    values.append(value)
if values[0] != values[1]:
    raise SystemExit(f"the clean passes differ: {values}")
if any(abs(value - expected) > tolerance for value in values):
    raise SystemExit(f"outside registered tolerance: {values}; expected {expected} +/- {tolerance}")
print(f"PASS1 {values[0]:.8f}")
print(f"PASS2 {values[1]:.8f}")
print(f"VALUE {name} {values[1]:.8f}")
PY

echo '== record the extraction proof'
python3 tools/verify_sources.py record --repo . --id "$ID" --pre "$SCR/manifest.pre" --mid "$SCR/manifest.mid" --post "$SCR/manifest.post" \
  --command "$BUILD" --archive-file "$SCR/source/aatk.f" --range 3:4148 --extracted hf86.f > "$E/record.log"
cat "$E/record.log"
echo "== complete; scratch kept at $SCR until the report is committed"
