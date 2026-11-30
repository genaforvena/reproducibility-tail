#!/usr/bin/env bash
# Rebuilds and reruns the registered claim for bratley1988-sobol-659
# (ACM TOMS Algorithm 659, Bratley & Fox 1988; netlib.org/toms/659.gz).
# All fetching and all execution of the authors' code go through tools/sandbox.sh.
#
# Fetch: the only network step. The archive sha256 is checked on every run. gfortran is
#        installed under /work/env with micromamba (conda-forge) when absent, because
#        this host has no system Fortran compiler.
# Unpack: cut the shell archive from its '#! /bin/sh' line and run it in an empty tree.
# G1:     the authors' own driver.f and src.f compile unmodified with gfortran -O2;
#         the unmodified driver reads '20 10000' then '0 0' and prints the first res block.
# No patch is made: the verdict has basis `original`.
set -uo pipefail
ID=bratley1988-sobol-659
URL=https://www.netlib.org/toms/659.gz
EXPECT=819a914ef832bbeed0e8ca08f47acf2d270628f5f33f1c083bee57c58beec53c
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: 659.gz (sha256 checked) and gfortran in /work/env if missing"
tools/sandbox.sh --fetch "$ID" -- bash -c "set -e; \
  test -s /work/659.gz || curl -fsSL -o /work/659.gz '$URL'; \
  echo '$EXPECT  /work/659.gz' | sha256sum -c - > /work/archive-sha256-check.txt; \
  cat /work/archive-sha256-check.txt; \
  test -x /work/env/bin/gfortran || { \
    curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; \
    mkdir -p /work/mm && tar -xjf /work/mm.tar.bz2 -C /work/mm bin/micromamba; \
    /work/mm/bin/micromamba create -y -q -r /work/mm/root -p /work/env -c conda-forge --override-channels gfortran; \
  }; /work/env/bin/gfortran --version | head -1"
cp "$SCR/archive-sha256-check.txt" "$E/archive-sha256-check.txt"
grep -q ': OK' "$SCR/archive-sha256-check.txt" || { echo "archive sha256 mismatch"; exit 1; }

echo "== unpack the authors' shell archive in an empty tree"
tools/sandbox.sh "$ID" -- bash -c 'set -e; rm -rf /work/tree; mkdir -p /work/tree; cd /work/tree; \
  gzip -dc /work/659.gz | sed -n "/^#! \/bin\/sh/,\$p" > /work/unpack.sh; \
  /bin/sh /work/unpack.sh; find /work/tree -type f | sort' > "$E/unpack.log" 2>&1
cat "$E/unpack.log"

echo "== G1 original attempt: compile the unmodified authors' sources with gfortran -O2"
tools/sandbox.sh "$ID" -- bash -c 'set -o pipefail; export PATH=/work/env/bin:$PATH; \
  rm -rf /work/build; mkdir -p /work/build; \
  gfortran -O2 /work/tree/Fortran77/Dp/Src/src.f /work/tree/Fortran77/Dp/Drivers/driver.f -o /work/build/test 2>&1; \
  echo "gfortran exit=${PIPESTATUS[0]}"; \
  printf "20 10000\n0 0\n" | /work/build/test > /work/build/out.txt 2>/work/build/err.txt; \
  echo "run exit=$?"; sed -n "1,10p" /work/build/out.txt; cat /work/build/err.txt' \
  > "$E/original-attempt.log" 2>&1
cat "$E/original-attempt.log"

echo "== shipped reference and produced output"
cp "$SCR/tree/Fortran77/Dp/Drivers/res" "$E/shipped-res.txt"
sha256sum "$E/shipped-res.txt" | tee "$E/shipped-res.sha256"
cp "$SCR/build/out.txt" "$E/run-pass1.out"
cp "$SCR/build/err.txt" "$E/run-pass1.err" 2>/dev/null || true

val() { awk '/EI = ESTIMATE OF INTEGRAL/ {f=1; next} f && /EI = / {print $NF; exit}' "$1"; }
OURS="$(val "$E/run-pass1.out")"
[ -n "$OURS" ] || { echo "no EI value in the driver output"; exit 1; }
awk -v ours="$OURS" 'BEGIN {printf "shipped 1.01214821, ours %s, difference %.3g (tol 1e-06)\n", ours, ours - 1.01214821}'
echo "VALUE ei_20_10000 $OURS"
