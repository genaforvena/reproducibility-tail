#!/usr/bin/env bash
set -euo pipefail
ID=adams1980-fishpack-hw3crt-error
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
E="$root/reports/$ID/evidence"
rm -rf "$SCR"
mkdir -p "$SCR"
cp "$E/netlib-sources.tar.gz" "$E/environment.explicit.txt" "$SCR/"

tools/sandbox.sh --fetch "$ID" -- bash -c "set -euo pipefail; cd /work; mkdir -p bin; curl -fsSL https://micro.mamba.pm/api/micromamba/linux-64/latest -o mm.tar.bz2; tar -xjf mm.tar.bz2 -C bin --strip-components=1 bin/micromamba; printf '%s  %s\\n' 701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd bin/micromamba | sha256sum -c -; { printf '@EXPLICIT\\n'; tail -n +2 /work/environment.explicit.txt; } > /work/environment.fixed.txt; MAMBA_ROOT_PREFIX=/work/mamba ./bin/micromamba create -y -q -p /work/env -f /work/environment.fixed.txt; /work/env/bin/x86_64-conda-linux-gnu-gfortran --version | head -1" > "$E/recipe-fetch.log" 2>&1

tools/sandbox.sh "$ID" -- bash -c 'set -euo pipefail; cd /work; mkdir -p src; tar -xzf netlib-sources.tar.gz -C src; F=/work/env/bin/x86_64-conda-linux-gnu-gfortran; for pass in 1 2; do mkdir -p build$pass; cd build$pass; for src in ../src/*.f ../src/fftpack/*.f; do "$F" -std=legacy -O0 -c "$src" -o "$(basename "${src%.f}").o"; done; /work/env/bin/x86_64-conda-linux-gnu-ar rcs libfishpack.a *.o; "$F" -std=legacy -O0 ../src/tsthw3crt.f -L. -lfishpack -o hw3crt-example; ./hw3crt-example > run.out; cd /work; done; awk '\''/your computer is/{p=1} p && /discretization error =/{print $NF; exit}'\'' build1/run.out > value1; awk '\''/your computer is/{p=1} p && /discretization error =/{print $NF; exit}'\'' build2/run.out > value2; test "$(cat value1)" = "$(cat value2)"; value=$(awk '\''{printf "%.8f", $1}'\'' value1); printf "VALUE HW3CRT example maximum discretization error %s\\n" "$value"' > "$E/recipe-run.log" 2>&1
awk '/^VALUE /{print}' "$E/recipe-run.log" | tee "$E/values.txt"
