#!/usr/bin/env bash
# Rebuilds and reruns the registered claim for renka1997-stripack-772
# (ACM TOMS 772, Renka 1997; netlib.org/toms/772.gz).
# All fetching and all execution of the authors' code go through tools/sandbox.sh.
#
# Fetch: the only network step. The archive sha256 is checked on every run. gfortran is
#        installed under /work/env with micromamba (conda-forge) when absent, because this
#        host has no system Fortran compiler.
# Unpack: cut the shell archive at its '#! /bin/sh' line and run it in an empty tree.
# G1:     the authors' two Fortran files do not link: the driver calls I1MACH, which 772.gz
#         does not ship (evidence/original-attempt-link.log). Per G1 this is tried first.
# Patch:  impl/i1mach.f supplies the PORT/SLATEC unit-number function from its documented
#         specification. The authors' sources are not edited; the stub lives outside their
#         tree and is linked in. Basis: patched (build-only per three source manifests).
# Claim:  shipped Fortran77/Drivers/Sp/res, Voronoi region for node 1, triangle 8 row,
#         latitude 73.826469, registered tolerance 1e-3 absolute.
set -uo pipefail
ID=renka1997-stripack-772
URL=https://www.netlib.org/toms/772.gz
EXPECT=a4b762a45aa02de47291d7ba1c1290ce3ff46fd1b9c33b1b44f85a2a5f6fa918
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: 772.gz (sha256 checked) and gfortran in /work/env if missing"
tools/sandbox.sh --fetch "$ID" -- bash -c "set -e; \
  test -s /work/772.gz || curl -fsSL -o /work/772.gz '$URL'; \
  echo '$EXPECT  /work/772.gz' | sha256sum -c - > /work/archive-sha256-check.txt; \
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
  gzip -dc /work/772.gz | sed -n "/^#! \/bin\/sh/,\$p" > /work/unpack.sh; \
  /bin/sh /work/unpack.sh; find /work/tree -type f | sort' > "$E/unpack.log" 2>&1
cat "$E/unpack.log"

echo "== patch step: copy the I1MACH stub to /work/impl (authors' tree untouched)"
mkdir -p "$SCR/impl" && cp "$here/impl/i1mach.f" "$SCR/impl/i1mach.f" || exit 1

python3 tools/verify_sources.py manifest "$SCR/tree" > "$SCR/manifest.pre" || exit 1
echo "== manifest mid, immediately before the build commands"
python3 tools/verify_sources.py manifest "$SCR/tree" > "$SCR/manifest.mid" || exit 1

echo "== G1 original attempt: link the unmodified authors' sources, no I1MACH stub"
tools/sandbox.sh "$ID" -- bash -c 'export PATH=/work/env/bin:$PATH; rm -rf /work/orig; mkdir -p /work/orig; cd /work/orig; \
  gfortran -O2 -c /work/tree/Fortran77/Src/Sp/src.f -o src.o && \
  gfortran -O2 -c /work/tree/Fortran77/Drivers/Sp/driver.f -o driver.o && \
  gfortran -O2 driver.o src.o -o stritest; echo link_exit=$?' > "$E/original-attempt-link.log" 2>&1
cat "$E/original-attempt-link.log"
grep -q 'undefined reference to .i1mach_' "$E/original-attempt-link.log" || { echo "G1 attempt did not fail on I1MACH as recorded"; exit 1; }

echo "== build commands (authors' sources unmodified, stub linked in)"
tools/sandbox.sh "$ID" -- bash -c 'mkdir -p /work/build; export PATH=/work/env/bin:$PATH; gfortran -O2 -c /work/impl/i1mach.f -o /work/build/i1mach.o' || exit 1
tools/sandbox.sh "$ID" -- bash -c 'export PATH=/work/env/bin:$PATH; gfortran -O2 -c /work/tree/Fortran77/Src/Sp/src.f -o /work/build/src.o' || exit 1
tools/sandbox.sh "$ID" -- bash -c 'export PATH=/work/env/bin:$PATH; gfortran -O2 -c /work/tree/Fortran77/Drivers/Sp/driver.f -o /work/build/driver.o' || exit 1
tools/sandbox.sh "$ID" -- bash -c 'export PATH=/work/env/bin:$PATH; gfortran -O2 /work/build/driver.o /work/build/src.o /work/build/i1mach.o -o /work/build/stritest' || exit 1

echo "== manifest post (after the build)"
python3 tools/verify_sources.py manifest "$SCR/tree" > "$SCR/manifest.post" || exit 1

if [ -f "$root/reports/$ID/result.json" ]; then
  python3 tools/verify_sources.py record --repo "$root" --id "$ID" \
    --pre "$SCR/manifest.pre" --mid "$SCR/manifest.mid" --post "$SCR/manifest.post" \
    --command 'export PATH=/work/env/bin:$PATH; gfortran -O2 -c /work/impl/i1mach.f -o /work/build/i1mach.o' \
    --command 'export PATH=/work/env/bin:$PATH; gfortran -O2 -c /work/tree/Fortran77/Src/Sp/src.f -o /work/build/src.o' \
    --command 'export PATH=/work/env/bin:$PATH; gfortran -O2 -c /work/tree/Fortran77/Drivers/Sp/driver.f -o /work/build/driver.o' \
    --command 'export PATH=/work/env/bin:$PATH; gfortran -O2 /work/build/driver.o /work/build/src.o /work/build/i1mach.o -o /work/build/stritest' \
    > "$E/record.log" 2>&1
  cat "$E/record.log"
fi

echo "== run the unmodified authors' driver on its hard-coded 9-node data"
tools/sandbox.sh "$ID" -- bash -c 'set -e; rm -rf /work/run1; mkdir -p /work/run1; cd /work/run1; \
  /work/build/stritest < /dev/null > stdout.txt 2> stderr.txt; echo run_exit=$?; \
  sed -n "84,94p" res; wc -c res res_3.eps res_4.eps stdout.txt stderr.txt' > "$E/run-pass1.log" 2>&1
cat "$E/run-pass1.log"
cp "$SCR/run1/res" "$E/run-pass1-res.txt"
cp "$SCR/run1/stderr.txt" "$E/run-pass1.err"
cp "$SCR/tree/Fortran77/Drivers/Sp/res" "$E/shipped-res.txt"
sha256sum "$E/shipped-res.txt" "$E/run-pass1-res.txt" > "$E/res-sha256.txt"
cat "$E/res-sha256.txt"

val() { awk '/Voronoi region for node/ {f=1; next} f && /^ *[0-9]+ +[0-9]/ {print $2; exit}' "$1"; }
OURS="$(val "$E/run-pass1-res.txt")"
SHIPPED="$(val "$E/shipped-res.txt")"
[ -n "$OURS" ] || { echo "no Voronoi latitude in the produced res"; exit 1; }
awk -v ours="$OURS" -v paper="$SHIPPED" 'BEGIN {printf "shipped %s, ours %s, difference %.3g (tol 1e-03)\n", paper, ours, ours - paper}'
echo "VALUE voronoi_lat_tri8_9nodes $OURS"
