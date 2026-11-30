#!/usr/bin/env bash
# Rebuilds and reruns the TOMS 868 (Espelid 2007, da3glob) claim.
#
# Fetch (the only network step) checks the archive sha256 and installs Octave
# from conda-forge into the sandbox scratch when it is not already there.
# G1: the authors' shipped simple_test.m is run unchanged; it fails because
# Matlab/Src/da3glob.m is truncated one 'end' before EOF in the archive.
# The shipped driver also calls 'quadl', absent from Octave 10.3.0; that call
# computes the fourth, unclaimed value and does not touch the claim.
# Patch: append one 'end' to a COPY of da3glob.m, closing the final if in
# exactly the same way the authors' sibling da2glob.m closes its rule33.
# No algorithm, weight, tolerance or input is changed. Both passes run the
# authors' da3glob(@simple_example,[0,1],1e-12,0,1) with the documented args,
# pass 2 from a fresh unpack of the same archive bytes.
set -uo pipefail
ID=espelid2007-gdaq-868
URL=https://netlib.org/toms/868.zip
SHA=4517c58ebf74b3ac0721daed96d9744fcec6b55d508c9aff30c46de342fbb5b3
REF_SHA=eafe8e6b01807b4cf6876cca5b0ea0a27fd37a34a1cce8879a81de9951ee00f6
SRC_SHA=8ece7c946fcc3a0c93b4dbfd3aa893c6b6b0f633fab1e91303bc83f2a1fa0fe9
SIB_SHA=7130aa2497405ff03f8d1bf9af8755a2dd45aceab5d0a412b3dd1ae9f4cf74f2
PAPER=0.01349248564949
TOL=0.000000000001
NAME='da3glob q_estimate(3) (shipped Matlab/Drivers/simple_test.m)'
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E/reference" "$SCRATCH"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: 868.zip (sha256 checked) and Octave if missing"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; cd /work; \
  curl -fsSL --max-time 180 -o /work/868.zip '$URL'; \
  echo '$SHA  /work/868.zip' | sha256sum -c -; \
  rm -rf /work/tree; \
  python3 -c 'import zipfile; z=zipfile.ZipFile(\"/work/868.zip\"); ns=z.namelist(); \
    assert all(not n.startswith(\"/\") and \"..\" not in n.split(\"/\") for n in ns); \
    z.extractall(\"/work/tree\")'; \
  wc -c /work/868.zip > /work/fetched-size.txt; \
  sha256sum /work/tree/868/Matlab/Drivers/simple_test.m \
    /work/tree/868/Matlab/Drivers/simple_example.m \
    /work/tree/868/Matlab/Src/da3glob.m \
    /work/tree/868/Matlab/Src/da2glob.m > /work/member-hashes.txt; \
  if test ! -x /work/oct/bin/octave; then \
    curl -fsSL --max-time 300 -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; \
    mkdir -p /work/bin; tar -xjf /work/mm.tar.bz2 -C /work/bin --strip-components=1 bin/micromamba; \
    MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/oct -c conda-forge octave; \
  fi; \
  /work/oct/bin/octave --version 2>/work/octave-version-stderr.txt | head -1 > /work/octave-version.txt; \
  cat /work/fetched-size.txt /work/octave-version.txt /work/member-hashes.txt" || { echo FETCH-FAILED; exit 1; }
for f in fetched-size.txt octave-version.txt octave-version-stderr.txt member-hashes.txt; do
  cp "$SCRATCH/$f" "$E/$f" || exit 1
done
cp "$SCRATCH/tree/868/Matlab/Drivers/simple_test.m" "$E/reference/simple_test.m" || exit 1
cp "$SCRATCH/tree/868/Matlab/Drivers/simple_example.m" "$E/simple_example.m" || exit 1
cp "$SCRATCH/tree/868/Matlab/Src/da3glob.m" "$E/da3glob.shipped.m" || exit 1
cp "$SCRATCH/tree/868/Matlab/Src/da2glob.m" "$E/reference/da2glob.m" || exit 1
echo "$REF_SHA  $E/reference/simple_test.m" | sha256sum -c - || exit 1
echo "$SRC_SHA  $E/da3glob.shipped.m" | sha256sum -c - || exit 1
echo "$SIB_SHA  $E/reference/da2glob.m" | sha256sum -c - || exit 1
cat "$E/fetched-size.txt" "$E/octave-version.txt" "$E/member-hashes.txt"

echo "== G1 original attempt: the authors' simple_test.m, unmodified"
tools/sandbox.sh "$ID" -- sh -c 'mkdir -p /work/orig && cd /work/orig && \
  /work/oct/bin/octave --no-gui --quiet \
    --path /work/tree/868/Matlab/Src --path /work/tree/868/Matlab/Drivers \
    /work/tree/868/Matlab/Drivers/simple_test.m > /work/orig-out.txt 2>/work/orig-err.txt; \
  echo run_exit=$? >> /work/orig-status.txt; cat /work/orig-status.txt; cat /work/orig-err.txt' > "$E/original-attempt.log" 2>&1
cp "$SCRATCH/orig-out.txt" "$E/original-stdout.txt" || exit 1
cp "$SCRATCH/orig-err.txt" "$E/original-stderr.txt" || exit 1
echo "G1 original attempt exit: $(cat "$SCRATCH/orig-status.txt")"

# Our caller: runs the authors' function with the exact arguments of simple_test.m.
cat > "$E/ours-run.m" <<'OCT'
[q,nfun]=da3glob(@simple_example,[0,1],1e-12,0,1);
printf('VALUE da3glob_q %.17g\n',q);
printf('nfun=%d\n',nfun);
OCT
cat "$E/ours-run.m" | tools/sandbox.sh "$ID" -- sh -c 'cat > /work/ours-run.m' || exit 1

echo "== pass 1: one-line EOF closure on a copy of da3glob.m"
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/patched1 /work/run1 && \
  mkdir -p /work/patched1/Src /work/run1 && \
  cp /work/tree/868/Matlab/Src/*.m /work/patched1/Src/ && \
  printf "   end\n" >> /work/patched1/Src/da3glob.m && \
  sha256sum /work/patched1/Src/da3glob.m > /work/patched-hash1.txt && \
  cd /work/run1 && \
  /work/oct/bin/octave --no-gui --quiet \
    --path /work/patched1/Src --path /work/tree/868/Matlab/Drivers \
    /work/ours-run.m > /work/out1.txt 2>/work/err1.txt; echo run_exit=$? > /work/status1.txt; \
  cat /work/status1.txt; grep "^VALUE\|^nfun=" /work/out1.txt; cat /work/err1.txt'
grep -qx 'run_exit=0' "$SCRATCH/status1.txt" || { echo PASS1-FAILED; exit 1; }
cp "$SCRATCH/patched1/Src/da3glob.m" "$E/da3glob.patched.m" || exit 1
cp "$SCRATCH/patched-hash1.txt" "$E/patched-hash1.txt" || exit 1
cp "$SCRATCH/out1.txt" "$E/pass1-stdout.txt" || exit 1
cp "$SCRATCH/err1.txt" "$E/pass1-stderr.txt" || exit 1
diff "$E/da3glob.shipped.m" "$E/da3glob.patched.m" > "$E/diff-shipped-vs-patched.txt"

echo "== pass 2: fresh unpack of the same archive bytes, same one-line patch"
tools/sandbox.sh "$ID" -- sh -c 'set -e; rm -rf /work/tree2; \
  python3 -c "import zipfile; zipfile.ZipFile(\"/work/868.zip\").extractall(\"/work/tree2\")"; \
  echo fresh_unpack_exit=0' || { echo UNPACK-FAILED; exit 1; }
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/patched2 /work/run2 && \
  mkdir -p /work/patched2/Src /work/run2 && \
  cp /work/tree2/868/Matlab/Src/*.m /work/patched2/Src/ && \
  printf "   end\n" >> /work/patched2/Src/da3glob.m && \
  sha256sum /work/patched2/Src/da3glob.m > /work/patched-hash2.txt && \
  cd /work/run2 && \
  /work/oct/bin/octave --no-gui --quiet \
    --path /work/patched2/Src --path /work/tree2/868/Matlab/Drivers \
    /work/ours-run.m > /work/out2.txt 2>/work/err2.txt; echo run_exit=$? > /work/status2.txt; \
  cat /work/status2.txt; grep "^VALUE\|^nfun=" /work/out2.txt; cat /work/err2.txt'
grep -qx 'run_exit=0' "$SCRATCH/status2.txt" || { echo PASS2-FAILED; exit 1; }
cp "$SCRATCH/patched-hash2.txt" "$E/patched-hash2.txt" || exit 1
cp "$SCRATCH/out2.txt" "$E/pass2-stdout.txt" || exit 1
cp "$SCRATCH/err2.txt" "$E/pass2-stderr.txt" || exit 1

echo "== value: parse the shipped reference and both runs"
python3 -I - "$E/reference/simple_test.m" "$E/pass1-stdout.txt" "$E/pass2-stdout.txt" "$NAME" "$PAPER" "$TOL" <<'PY' | tee "$E/values.txt"
import re
import sys

ref = open(sys.argv[1], encoding="utf-8").read()
m = re.search(r"(?m)^%q =\s*\n\s*%([^\n]+)", ref)
assert m, "no printed q vector in the shipped simple_test.m"
nums = [float(x) for x in re.findall(r"\d+\.\d+(?:[eE][-+]?\d+)?", m.group(1))]
assert len(nums) == 4, nums
paper = nums[2]
assert abs(paper - float(sys.argv[5])) < 1e-15, (paper, sys.argv[5])
tol = float(sys.argv[6])
ours = []
for path in sys.argv[2:4]:
    vs = [float(x) for x in re.findall(r"(?m)^VALUE da3glob_q (\S+)\s*$", open(path, encoding="utf-8").read())]
    assert len(vs) == 1, (path, vs)
    ours.append(vs[0])
for v in ours:
    assert abs(v - paper) <= tol, (v, paper, tol)
assert abs(ours[0] - ours[1]) < 1e-15, ours
print(f"VALUE {sys.argv[4]} {ours[0]:.15g}")
print(f"reference_q={paper!r} pass1={ours[0]!r} pass2={ours[1]!r} tol={tol!r}")
PY
grep -q '^VALUE ' "$E/values.txt" || { echo VALUE-FAILED; exit 1; }
echo "== done; scratch at $SCRATCH"
