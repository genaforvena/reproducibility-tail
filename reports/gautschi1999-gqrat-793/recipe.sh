#!/usr/bin/env bash
# Rebuilds and reruns the registered claim for gautschi1999-gqrat-793
# (ACM TOMS 793, Gautschi 1999; netlib.org/toms/793.gz).
# All fetching and all execution of the authors' code go through tools/sandbox.sh.
#
# Fetch: the only network step; the archive sha256 is checked on every run.
#        gfortran is installed under /work/env with micromamba (conda-forge)
#        when absent, because this host has no system Fortran compiler.
# Unpack: cut the shell archive at its '#! /bin/sh' line and run it in an empty tree.
# G1:     the authors' documented Dp compile/link fails: d1mach.o (listed in
#         Doc/PackingList as SrcLibs:port and in Makefile_dp) and I1MACH are
#         absent from the archive (evidence/original-attempt-build.log).
# Patch:  impl/d1mach.f and impl/i1mach.f supply the PORT library routines from
#         their documented meanings, outside the authors' tree. Basis: patched
#         (build-only; manifests pre/mid/post compare only the authors' files).
# Claim:  shipped Fortran77/Drivers/Dp/res1 row n=1, m=2, integral
#         0.33489746814958D+01 = 3.3489746814958, tol 1e-12 absolute.
set -uo pipefail
ID=gautschi1999-gqrat-793
URL=https://www.netlib.org/toms/793.gz
EXPECT=4954baa4bd810fed3667e2fec71114492077910babeb410a5bed16c25272d034
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: 793.gz (sha256 checked) and gfortran in /work/env if missing"
tools/sandbox.sh --fetch "$ID" -- bash -c "set -e; \
  test -s /work/793.gz || curl -fsSL -o /work/793.gz '$URL'; \
  echo '$EXPECT  /work/793.gz' | sha256sum -c - > /work/archive-sha256-check.txt; \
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
  gzip -dc /work/793.gz | sed -n "/^#! \/bin\/sh/,\$p" > /work/unpack.sh; \
  /bin/sh /work/unpack.sh > /work/unpack.log 2>&1; find /work/tree -type f | sort' > "$E/unpack.log" 2>&1
cat "$E/unpack.log"

echo "== patch step: copy the PORT shims to /work/impl (authors' tree untouched)"
rm -rf "$SCR/impl" && mkdir -p "$SCR/impl" && cp "$here/impl/d1mach.f" "$here/impl/i1mach.f" "$SCR/impl/" || exit 1
tools/sandbox.sh "$ID" -- bash -c 'mkdir -p /work/build' || exit 1

python3 tools/verify_sources.py manifest "$SCR/tree" > "$SCR/manifest.pre" || exit 1
echo "== manifest mid, immediately before the build commands"
python3 tools/verify_sources.py manifest "$SCR/tree" > "$SCR/manifest.mid" || exit 1

echo "== G1 original attempt: authors' documented Dp compile and link, no PORT shims"
tools/sandbox.sh "$ID" -- bash -c 'export PATH=/work/env/bin:$PATH; rm -rf /work/orig; mkdir -p /work/orig; cd /work/orig; \
  gfortran -O2 -c /work/tree/Fortran77/Src/Dp/src.f -o src.o && \
  gfortran -O2 -c /work/tree/Fortran77/Drivers/Dp/driver1.f -o driver1.o && \
  gfortran -O2 driver1.o src.o -o test1; echo link_exit=$?' > "$E/original-attempt-build.log" 2>&1
cat "$E/original-attempt-build.log"
grep -q 'undefined reference to .d1mach_' "$E/original-attempt-build.log" || { echo "G1 attempt did not fail on D1MACH as recorded"; exit 1; }
grep -q 'undefined reference to .i1mach_' "$E/original-attempt-build.log" || { echo "G1 attempt did not fail on I1MACH as recorded"; exit 1; }

echo "== build commands (authors' sources unmodified, PORT shims linked in)"
tools/sandbox.sh "$ID" -- bash -c 'export PATH=/work/env/bin:$PATH; gfortran -O2 -c /work/impl/d1mach.f -o /work/build/d1mach.o' || exit 1
tools/sandbox.sh "$ID" -- bash -c 'export PATH=/work/env/bin:$PATH; gfortran -O2 -c /work/impl/i1mach.f -o /work/build/i1mach.o' || exit 1
tools/sandbox.sh "$ID" -- bash -c 'export PATH=/work/env/bin:$PATH; gfortran -O2 -c /work/tree/Fortran77/Src/Dp/src.f -o /work/build/src.o' || exit 1
tools/sandbox.sh "$ID" -- bash -c 'export PATH=/work/env/bin:$PATH; gfortran -O2 -c /work/tree/Fortran77/Drivers/Dp/driver1.f -o /work/build/driver1.o' || exit 1
tools/sandbox.sh "$ID" -- bash -c 'export PATH=/work/env/bin:$PATH; gfortran -O2 /work/build/driver1.o /work/build/src.o /work/build/d1mach.o /work/build/i1mach.o -o /work/build/test1' || exit 1

echo "== manifest post (after the build)"
python3 tools/verify_sources.py manifest "$SCR/tree" > "$SCR/manifest.post" || exit 1

if [ -f "$root/reports/$ID/result.json" ]; then
  python3 tools/verify_sources.py record --repo "$root" --id "$ID" \
    --pre "$SCR/manifest.pre" --mid "$SCR/manifest.mid" --post "$SCR/manifest.post" \
    --command 'export PATH=/work/env/bin:$PATH; gfortran -O2 -c /work/impl/d1mach.f -o /work/build/d1mach.o' \
    --command 'export PATH=/work/env/bin:$PATH; gfortran -O2 -c /work/impl/i1mach.f -o /work/build/i1mach.o' \
    --command 'export PATH=/work/env/bin:$PATH; gfortran -O2 -c /work/tree/Fortran77/Src/Dp/src.f -o /work/build/src.o' \
    --command 'export PATH=/work/env/bin:$PATH; gfortran -O2 -c /work/tree/Fortran77/Drivers/Dp/driver1.f -o /work/build/driver1.o' \
    --command 'export PATH=/work/env/bin:$PATH; gfortran -O2 /work/build/driver1.o /work/build/src.o /work/build/d1mach.o /work/build/i1mach.o -o /work/build/test1' \
    > "$E/record.log" 2>&1
  cat "$E/record.log"
fi

echo "== run the unmodified authors' DPTEST1 driver on its hard-coded data"
tools/sandbox.sh "$ID" -- bash -c 'set -e; rm -rf /work/run1; mkdir -p /work/run1; cd /work/run1; \
  /work/build/test1 < /dev/null > stdout.txt 2> stderr.txt; echo run_exit=$?; \
  wc -c stdout.txt stderr.txt; cat stdout.txt' > "$E/run-pass1.log" 2>&1
cat "$E/run-pass1.log"
cp "$SCR/run1/stdout.txt" "$E/run-pass1-stdout.txt"
cp "$SCR/run1/stderr.txt" "$E/run-pass1.err"
cp "$SCR/tree/Fortran77/Drivers/Dp/res1" "$E/shipped-res1.txt"
sha256sum "$E/shipped-res1.txt" "$E/run-pass1-stdout.txt" > "$E/stdout-sha256.txt"
cat "$E/stdout-sha256.txt"

OURS="$(awk '$1==1 && $2==2 {print $3; exit}' "$E/run-pass1-stdout.txt")"
SHIPPED="$(awk '$1==1 && $2==2 {print $3; exit}' "$E/shipped-res1.txt")"
[ -n "$OURS" ] || { echo "no n=1 m=2 integral in the produced output"; exit 1; }
python3 -c 'import sys; a=float(sys.argv[1].replace("D","E")); b=float(sys.argv[2].replace("D","E")); print("shipped %s, ours %s, difference %.3g (tol 1e-12)" % (sys.argv[2],sys.argv[1],a-b))' "$OURS" "$SHIPPED"
python3 -c 'import sys; print("VALUE rational_gauss_integral_n1_m2 %.14f" % float(sys.argv[1].replace("D","E")))' "$OURS"
