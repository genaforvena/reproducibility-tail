#!/usr/bin/env bash
# Rebuild and rerun Hauenstein and Sottile's alphaCertified Conic2 example.
# The authors' Makefile points to absent /home GMP/MPFR directories and forces
# static linking. The checked workaround supplies pinned shared libraries and
# uses a compiler shim that removes only the unsupported -static flag. Source
# manifests prove that no authors' source or build configuration was changed.
set -euo pipefail
ID=hauenstein2012-alphacertified-921
URL=https://netlib.org/toms/921.zip
SHA=8e1f311c531a1687fbbf1e14a283ad8c34acb061f34ab1b9c3923c0f53a705da
REFSHA=8d07d2cc855867867a05e72821410a50279a54863dcbadfa755b6dae2db6dc65
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="${E:-$here/evidence}"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E"
cd "$root"
exec > >(tee "${LOG:-$E/recipe-run.log}") 2>&1

# Start clean. Fetch only the public archive, unpack, and pin the source/reference bytes.
rm -rf "$SCR"
echo "== fetch registered archive and unpack the authors' source"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; cd /work; curl -fsSL -o 921.zip '$URL'; echo '$SHA  921.zip' | sha256sum -c -; unzip -q 921.zip; echo '$REFSHA  921/Conics/Conic2/output' | sha256sum -c -; mkdir -p 921/Download/unpacked; tar -xzf 921/Download/alphaCertifiedCode.tar.gz -C 921/Download/unpacked"
python3 -I tools/verify_sources.py manifest "$SCR/921/Download/unpacked/Code" > "$SCR/manifest.pre"

# Install dependency pins and a compiler shim in sandbox scratch, outside the authors' source tree.
echo "== install GMP 6.3.0 and MPFR 4.2.1; GCC is the sandbox system compiler"
tools/sandbox.sh --fetch "$ID" -- sh -c 'set -e; cd /work; if [ ! -x /work/bin/micromamba ]; then curl -fsSL -o mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; mkdir -p /work/bin; tar -xjf mm.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; fi; /work/bin/micromamba --version; MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/env -c conda-forge gmp=6.3.0 mpfr=4.2.1; /work/bin/micromamba list -p /work/env; gcc --version | head -1; cat > /work/bin/gcc-no-static <<'"'"'SHIM'"'"'
#!/usr/bin/env bash
args=()
for arg in "$@"; do
  if [[ "$arg" != "-static" ]]; then args+=("$arg"); fi
done
exec /usr/bin/gcc "${args[@]}"
SHIM
chmod +x /work/bin/gcc-no-static; sha256sum /work/bin/gcc-no-static'

# G1: try the authors' unmodified Makefile before the compiler workaround.
set +e
tools/sandbox.sh "$ID" -- sh -c 'cd /work/921/Download/unpacked/Code && make' > "$E/original-attempt.log" 2>&1
original_rc=$?
set -e
echo "original_make_exit=$original_rc" >> "$E/original-attempt.log"
cat "$E/original-attempt.log"

# Manifest 2 follows all environment setup and is immediately before the build commands.
python3 -I tools/verify_sources.py manifest "$SCR/921/Download/unpacked/Code" > "$SCR/manifest.mid"
BUILD_COMMAND="make -C /work/921/Download/unpacked/Code COMP=/work/bin/gcc-no-static GMP=/work/env MPFR=/work/env 'LIB=-lm -L/work/env/lib -lmpfr -lgmp -Wl,-rpath,/work/env/lib'"
RUN_COMMAND="cd /work/921/Conics && LD_LIBRARY_PATH=/work/env/lib /work/921/Download/unpacked/Code/alphaCertified Conic2.poly Conic2/nonsingular_solutions settings > /work/ours.output"
echo "== build command: $BUILD_COMMAND"
tools/sandbox.sh "$ID" -- sh -c "$BUILD_COMMAND"
echo "== authors' documented Conic2 certification command"
tools/sandbox.sh "$ID" -- sh -c "$RUN_COMMAND"
python3 -I tools/verify_sources.py manifest "$SCR/921/Download/unpacked/Code" > "$SCR/manifest.post"
cp "$SCR/ours.output" "$E/ours.output"

python3 -I tools/verify_sources.py record --repo . --id "$ID" --pre "$SCR/manifest.pre" --mid "$SCR/manifest.mid" --post "$SCR/manifest.post" --command "$BUILD_COMMAND" --command "$RUN_COMMAND"
python3 -I - "$E/ours.output" <<'PY'
import re, sys
text = open(sys.argv[1], encoding="utf-8", errors="replace").read()
m = re.search(r"Certified real distinct solutions:\s*(\d+)", text)
if not m:
    raise SystemExit("missing certified-real-distinct-solutions count")
print(f"VALUE Conic2_certified_real_distinct_solutions {int(m.group(1))}")
PY
