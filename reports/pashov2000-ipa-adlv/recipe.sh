#!/usr/bin/env bash
# Rebuild and run the authors' Pashov IPA Fortran test in tools/sandbox.sh.
set -euo pipefail
ID=pashov2000-ipa-adlv
URL=https://data.mendeley.com/public-files/datasets/7v33vxjxjv/files/8b64dd04-c482-4360-9e03-39807273763e/file_downloaded
SHA=1d0b460fc95bad58d333b90c545a694f527eb262e1484c35b600de2ceb707fa4
MICROMAMBA_ARCHIVE_SHA=9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b
MICROMAMBA_BINARY_SHA=701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E" "$SCR"
cd "$root"
LOG="${LOG:-$E/recipe-run.log}"
exec > >(tee "$LOG") 2>&1
cp "$E/compiler-lock.txt" "$SCR/compiler-lock.txt"

echo '== fetch pinned archive and compiler toolchain inside sandbox'
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; rm -rf /work/archive /work/run /work/data /work/bin /work/fortran9 /work/mamba /work/dl; mkdir -p /work/dl /work/archive /work/run /work/data /work/bin; cd /work/dl; curl -fsSL --retry 2 --connect-timeout 20 --max-time 180 -o adlv_v1_0.zip '$URL'; echo '$SHA  adlv_v1_0.zip' | sha256sum -c -; curl -fsSL --retry 2 --connect-timeout 20 --max-time 180 https://micro.mamba.pm/api/micromamba/linux-64/latest -o /work/dl/micromamba.tar.bz2; echo '$MICROMAMBA_ARCHIVE_SHA  /work/dl/micromamba.tar.bz2' | sha256sum -c -; tar -xjf /work/dl/micromamba.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; echo '$MICROMAMBA_BINARY_SHA  /work/bin/micromamba' | sha256sum -c -; MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -p /work/fortran9 -f /work/compiler-lock.txt; /work/bin/micromamba run -p /work/fortran9 /work/fortran9/bin/x86_64-conda-linux-gnu-gfortran --version; unzip -q adlv_v1_0.zip -d /work/archive; unzip -q /work/archive/CODE.ZIP -d /work/run; unzip -q /work/archive/TESTRUN.ZIP -d /work/data" > "$E/fetch-toolchain.log" 2>&1
# First manifest: immediately after the authors' source and test archives were unpacked, before any patch.
python3 -I tools/verify_sources.py manifest "$SCR/run" > "$SCR/manifest.pre"
cp "$SCR/manifest.pre" "$E/manifest.pre"
cat "$E/fetch-toolchain.log" | tail -n 8

echo '== original attempt: compile the shipped sources with default Fortran mode'
if tools/sandbox.sh pashov2000-ipa-adlv -- sh -c 'cd /work/run && /work/fortran9/bin/x86_64-conda-linux-gnu-gfortran -o original.exe SCHROED.FOR IPA.FOR' > "$E/original-attempt-recipe.log" 2>&1; then
  echo 'unexpected: default compile succeeded'
else
  echo "default compile exit=$? (expected failure; see evidence/original-attempt-recipe.log)"
fi

# The test inputs retain their original bytes. These aliases reproduce the case-insensitive,
# leading-space filename lookup that the Windows-era Fortran files use on a Linux filesystem.
tools/sandbox.sh pashov2000-ipa-adlv -- sh -c 'cd /work/data && ln -sfn Schroed.inf schroed.inf && ln -sfn Ipa.inf ipa.inf && ln -sfn Exp.pot "     exp.pot" && ln -sfn Start.dat "   start.dat" && ln -sfn Energ.dat "   energ.dat" && ln -sfn Deltau.in "   deltau.in"'

echo '== build unchanged authors sources with GNU Fortran 9.5 legacy mode'
# Second manifest is immediately before the build commands.
python3 -I tools/verify_sources.py manifest "$SCR/run" > "$SCR/manifest.mid"
cp "$SCR/manifest.mid" "$E/manifest.mid"
tools/sandbox.sh pashov2000-ipa-adlv -- sh -c 'cd /work/run && /work/fortran9/bin/x86_64-conda-linux-gnu-gfortran -std=legacy -o schroed.exe SCHROED.FOR'
tools/sandbox.sh pashov2000-ipa-adlv -- sh -c 'cd /work/run && /work/fortran9/bin/x86_64-conda-linux-gnu-gfortran -std=legacy -o ipa.exe IPA.FOR'
# Third manifest: immediately after the authors' build commands.
python3 -I tools/verify_sources.py manifest "$SCR/run" > "$SCR/manifest.post"
cp "$SCR/manifest.post" "$E/manifest.post"

echo '== run authors test inputs'
tools/sandbox.sh pashov2000-ipa-adlv -- sh -c 'cd /work/data && /work/run/schroed.exe && /work/run/ipa.exe'
tools/sandbox.sh pashov2000-ipa-adlv -- sh -c 'unzip -p /work/archive/TESTRUN.ZIP Energout.tst' > "$E/reference-Energout.tst"
cp "$SCR/data/energout.tst" "$E/produced-Energout.tst"
sha256sum "$E/reference-Energout.tst" | tee "$E/reference-Energout.sha256"
python3 -I - "$E/produced-Energout.tst" "$E/reference-Energout.tst" <<'PY'
import re, sys

def first(path):
    text = open(path, encoding="ascii", errors="replace").read()
    m = re.search(r"^\s*1\s+0\s+10\s+([-+]?\d+(?:\.\d*)?(?:[Ee][-+]?\d+)?)", text, re.M)
    if not m:
        raise SystemExit(f"no v=0, J=10 first record in {path}")
    return float(m.group(1)), m.group(1)

ours, token = first(sys.argv[1])
reference, _ = first(sys.argv[2])
if abs(ours - reference) > 5e-6:
    raise SystemExit(f"outside registered tolerance: {ours} vs {reference}")
print(f"VALUE EOUT_V0_J10 {token}")
PY
