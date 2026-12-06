#!/usr/bin/env bash
set -euo pipefail
ID=underwood1975-block-lanczos-converged-count
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E" "$SCRATCH"
cp "$E/environment.explicit.txt" "$SCRATCH/environment.explicit.txt"

tools/sandbox.sh --fetch "$ID" -- bash -c 'set -euo pipefail
mkdir -p /work/bin /work/source /work/deps
curl -fsSL --max-time 120 https://micro.mamba.pm/api/micromamba/linux-64/2.0.5 -o /work/mm.tar.bz2
tar -xjf /work/mm.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba
echo "b4bdd7100b673debcc99bbf4b3f1c957b4b7698a6e1a9e63243ca724c91ce9d2  /work/bin/micromamba" | sha256sum -c -
MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/env -f /work/environment.explicit.txt
curl -fsSL --max-time 120 https://netlib.org/go/underwood.f -o /work/source/underwood.f
curl -fsSL --max-time 120 https://netlib.org/go/underwood-out -o /work/underwood-out
curl -fsSL --max-time 120 https://netlib.org/eispack/tred2.f -o /work/deps/tred2.f
curl -fsSL --max-time 120 https://netlib.org/eispack/tql2.f -o /work/deps/tql2.f
curl -fsSL --max-time 120 https://netlib.org/eispack/pythag.f -o /work/deps/pythag.f
cd /work
printf "%s  %s\n" \
  ebf87949ae1f51529f2a70bb6008cbdef238dd9fddad6605122e6cef797a862c source/underwood.f \
  602f77c309ea358700bf9d68497fdcc585459149661c883078cd5093e3968ce2 underwood-out \
  38ffc6404e9e2f612e6b3ec11f3325a62acbec6705d59f89df45be15e400788c deps/tred2.f \
  b2fdcd25e88e9c5aa58a9fc6521c57514c67a084d00d9add7b97a02a892aed9c deps/tql2.f \
  4e331058d98cb8040063538a351f29eba404d86bffdfde6c4ef149b6c3295e50 deps/pythag.f | sha256sum -c -
/work/env/bin/x86_64-conda-linux-gnu-gfortran --version | head -1 > /work/compiler-version.txt
/work/bin/micromamba --version > /work/micromamba-version.txt
' > "$E/fetch.log" 2>&1
cp "$SCRATCH/source/underwood.f" "$E/underwood.f"
cp "$SCRATCH/underwood-out" "$E/reference-underwood-out.txt"
mkdir -p "$E/dependencies"
cp "$SCRATCH/deps/tred2.f" "$SCRATCH/deps/tql2.f" "$SCRATCH/deps/pythag.f" "$E/dependencies/"
cp "$SCRATCH/compiler-version.txt" "$E/compiler-version.txt"
cp "$SCRATCH/micromamba-version.txt" "$E/micromamba-version.txt"

python3 tools/verify_sources.py manifest "$SCRATCH/source" > "$E/manifest.pre"
python3 tools/verify_sources.py manifest "$SCRATCH/source" > "$E/manifest.mid"
BUILD_COMMAND="tools/sandbox.sh underwood1975-block-lanczos-converged-count -- bash -c 'set -euo pipefail; mkdir -p /work/pass1 /work/pass2; /work/env/bin/x86_64-conda-linux-gnu-gfortran -std=legacy -O0 /work/source/underwood.f /work/deps/tred2.f /work/deps/tql2.f /work/deps/pythag.f -o /work/pass1/underwood; (cd /work/pass1 && ./underwood > run.log 2>&1); /work/env/bin/x86_64-conda-linux-gnu-gfortran -std=legacy -O2 /work/source/underwood.f /work/deps/tred2.f /work/deps/tql2.f /work/deps/pythag.f -o /work/pass2/underwood; (cd /work/pass2 && ./underwood > run.log 2>&1); cp /work/pass1/run.log /work/pass1.log; cp /work/pass2/run.log /work/pass2.log'"
eval "$BUILD_COMMAND"
python3 tools/verify_sources.py manifest "$SCRATCH/source" > "$E/manifest.post"
cp "$SCRATCH/pass1.log" "$E/pass1.log"
cp "$SCRATCH/pass2.log" "$E/pass2.log"
python3 tools/verify_sources.py record --repo . --id "$ID" --pre "$E/manifest.pre" --mid "$E/manifest.mid" --post "$E/manifest.post" --command "$BUILD_COMMAND"
python3 - "$E/reference-underwood-out.txt" "$E/pass1.log" "$E/pass2.log" <<'PY'
import re
import sys

pattern = re.compile(r"=>M,IECODE=\s*(\d+)\s+(\d+)")
values = []
for path in sys.argv[1:]:
    matches = pattern.findall(open(path, encoding="utf-8", errors="replace").read())
    if len(matches) != 1:
        raise SystemExit(f"{path}: expected one M,IECODE record, found {len(matches)}")
    values.append(tuple(map(int, matches[0])))
if values != [(4, 0), (4, 0), (4, 0)]:
    raise SystemExit(f"reference/pass mismatch: {values}")
print("VALUE MINVAL converged eigenpair count M 4")
PY
