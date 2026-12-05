#!/usr/bin/env bash
# Reproduce the bounded build attempt for the Netlib SCHEDULE Sequent archive.
# No value was produced: the archive requires the Sequent multiprocessor compiler
# and runtime (including its shared-memory C extension).
set -euo pipefail
ID=dongarra-sorensen1986-schedule-sequent-residual
URL=https://netlib.org/sequent/schedule
SHA=aa76b929528f1378cafd1d475e05f29cdcaf352ca6fcd6e5904e58069e8de7b1
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== reset this paper's owned scratch directory"
rm -rf "$SCR"

echo '== fetch and verify the published shell archive'
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; curl -fsSL -o /work/schedule.sh '$URL'; echo '$SHA  /work/schedule.sh' | sha256sum -c"
cp "$SCR/schedule.sh" "$E/archive-schedule.sh"

echo "== extract the authors' archive inside the sandbox"
tools/sandbox.sh "$ID" -- sh -c 'cd /work && sh schedule.sh'
cp "$SCR/oldtest" "$E/oldtest"
sha256sum "$E/oldtest"

echo '== G1 documented build attempt'
if tools/sandbox.sh "$ID" -- sh -c 'cd /work && make xeig' > "$E/original-attempt-build.log" 2>&1; then
  echo 'unexpected: documented build succeeded'
else
  echo "documented build failed with exit $?"
  tail -20 "$E/original-attempt-build.log"
fi

echo '== install the available GNU Fortran toolchain in the sandbox'
tools/sandbox.sh --fetch "$ID" -- sh -c 'set -e; test -x /work/bin/micromamba || { curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; tar -xjf /work/mm.tar.bz2 -C /work bin/micromamba; }; test -x /work/env/bin/gfortran || /work/bin/micromamba create -y -q -p /work/env -r /work/mamba -c conda-forge gfortran make; /work/env/bin/gfortran --version | head -1 > /work/gfortran-version.txt'
cp "$SCR/gfortran-version.txt" "$E/gfortran-version.txt"

echo '== retry the source build with GNU Fortran, removing only the unsupported -mp flag'
if tools/sandbox.sh "$ID" -- sh -c 'set -e; cat > /work/bin/fortran <<'"'"'EOF'"'"'
#!/bin/bash
args=()
for arg in "$@"; do case "$arg" in -mp) ;; *) args+=("$arg");; esac; done
exec /work/env/bin/gfortran "${args[@]}"
EOF
chmod +x /work/bin/fortran; export PATH=/work/bin:/work/env/bin:$PATH; cd /work; make sched; make xeig; timeout 180 ./xeig < data' > "$E/gnu-fortran-attempt.log" 2>&1; then
  echo 'unexpected: GNU Fortran build and test succeeded'
else
  echo "GNU Fortran build failed with exit $?"
  tail -35 "$E/gnu-fortran-attempt.log"
fi

echo "BLOCKED: the authors' Sequent compiler/runtime is unavailable; no residual was produced."
