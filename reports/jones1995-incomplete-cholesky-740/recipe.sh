#!/usr/bin/env bash
# Rebuilds and reruns the TOMS 740 (Jones & Plassmann 1995) shipped-reference claim.
# Fetch (only network step, in the sandbox): netlib 740.gz, sha256 checked against the queue
# entry, gunzipped to /work/pre/740/740.f (verbatim bytes, renamed to the .f name the archive
# gives it in its "C*** src.f" marker). gfortran (conda-forge, micromamba) goes to /work/env.
#
# Original attempt (G1): the shipped file is compiled whole with gfortran -O2. It fails
# because the same file also carries the authors' c*** output block after the last END; those
# lines are not Fortran. Both G1 logs are kept under evidence/.
#
# Patch (basis patched, kind extraction): the build takes the verbatim line range 1:1789 of
# the authors' file into src.f. This is exactly the program part, ending at its last END; no
# statement, DATA value or comment is changed. The recipe cuts the range from the fetched
# bytes on every run, and tools/verify_sources.py proves the pre/mid/post byte boundaries.
#
# Claim: the arrowhead STANDARD Frobenius norm printed as 4.82D-01 in the shipped c*** output
# block, tolerance 5e-4. The driver computes it from the fixed 20x20 arrowhead matrix; the
# COLUMN (3.22D-01) and ROW (1.10D+00) norms on the same matrix are not the claim.
# Two passes (G3): pass 1 uses gfortran -O2 in the extraction build; pass 2 rebuilds from a
# clean copy of the archive bytes with -O0 in a separate directory. Both must agree.
set -uo pipefail
ID=jones1995-incomplete-cholesky-740
URL=https://www.netlib.org/toms/740.gz
SHA=04d96e37307a71e4acebccbccd965ef4fdc803f678fbbc1e766c53d6854ca7a4
REF_SHA=97627df254f6fe8200020de86160e387a71a0fa5d4055beb91b99de60082a922
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E/reference" "$SCRATCH"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo "== fetch: 740.gz (sha256 checked), gunzipped to /work/pre/740/740.f; gfortran into /work/env if missing"
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; mkdir -p /work/pre/740 && cd /work/pre/740 && \
  curl -fsSL -o /work/740.gz '$URL'; echo '$SHA  /work/740.gz' | sha256sum -c -; gzip -dc /work/740.gz > /work/pre/740/740.f; \
  sha256sum /work/pre/740/740.f > /work/checked-sha.txt; \
  test -x /work/env/bin/gfortran || { curl -fsSL -o /work/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest; \
    mkdir -p /work/bin; tar -xjf /work/mm.tar.bz2 -C /work bin/micromamba; \
    /work/bin/micromamba create -y -q -p /work/env -r /work/mamba -c conda-forge gfortran; }; \
  /work/env/bin/gfortran --version | head -1 > /work/gfortran-version.txt" || { echo "FETCH-FAILED"; exit 1; }
cp "$SCRATCH/gfortran-version.txt" "$E/gfortran-version.txt"
cp "$SCRATCH/checked-sha.txt" "$E/checked-sha.txt"
cat "$E/gfortran-version.txt" "$E/checked-sha.txt"

echo "== shipped reference: the authors' c*** output block, lines 1790-1886 of the same file"
sed -n '1790,1886p' "$SCRATCH/pre/740/740.f" > "$E/reference/output-block.txt"
echo "$REF_SHA  $E/reference/output-block.txt" | sha256sum -c - || exit 1
head -1 "$E/reference/output-block.txt"

echo "== G1 original attempts: the authors' file compiled whole, without any extraction"
tools/sandbox.sh "$ID" -- sh -c 'export PATH=/work/env/bin:$PATH; cd /work/pre/740 && \
  gfortran -O2 -o /work/as-is 740.f 2>&1; echo build_exit=$?' > "$E/original-attempt-build.txt" 2>&1
grep -E 'build_exit=|Error:' "$E/original-attempt-build.txt" | head -4
tools/sandbox.sh "$ID" -- sh -c 'export PATH=/work/env/bin:$PATH; cd /work/pre/740 && \
  cp 740.f /work/740.src && gfortran -O2 -o /work/as-is2 /work/740.src 2>&1; echo build_exit=$?' > "$E/original-attempt-2-build.txt" 2>&1
grep -E 'build_exit=|file format not recognized|syntax error' "$E/original-attempt-2-build.txt" | head -4

echo "== manifest pre: the unpacked archive bytes as shipped, before any patch"
python3 -I tools/verify_sources.py manifest "$SCRATCH/pre/740" > "$SCRATCH/manifest.pre"
cat "$SCRATCH/manifest.pre"

echo "== patch step: copy the verbatim program range 1:1789 into src.f in a fresh build copy"
tools/sandbox.sh "$ID" -- sh -c 'rm -rf /work/build && cp -r /work/pre/740 /work/build && cd /work/build && \
  sed -n "1,1789p" 740.f > src.f; wc -c 740.f src.f' > "$E/patch.log" 2>&1
cat "$E/patch.log"

echo "== manifest mid: immediately before the build"
python3 -I tools/verify_sources.py manifest "$SCRATCH/build" > "$SCRATCH/manifest.mid"
cat "$SCRATCH/manifest.mid"

echo "== build: the extracted program with the authors' driver, gfortran -O2"
tools/sandbox.sh "$ID" -- sh -c 'export PATH=/work/env/bin:$PATH; cd /work/build && \
  gfortran -O2 -o driver src.f; echo build_exit=$?' > "$E/build.log" 2>&1
grep -E 'build_exit=|Error:' "$E/build.log" | head -5

echo "== manifest post: after the build"
python3 -I tools/verify_sources.py manifest "$SCRATCH/build" > "$SCRATCH/manifest.post"
cat "$SCRATCH/manifest.post"

echo "== record the extraction proof (skipped on the first run, before result.json exists)"
if [ -f "reports/$ID/result.json" ]; then
  python3 -I tools/verify_sources.py record --repo . --id "$ID" \
    --pre "$SCRATCH/manifest.pre" --mid "$SCRATCH/manifest.mid" --post "$SCRATCH/manifest.post" \
    --command 'gfortran -O2 -o driver src.f' \
    --archive-file "$SCRATCH/pre/740/740.f" --range "1:1789" --extracted src.f > "$E/record.log" 2>&1
  echo "record_exit=$?"
  cat "$E/record.log"
else
  echo "record skipped: result.json not written yet"
fi

echo "== run pass 1: the built driver with stdin closed"
tools/sandbox.sh "$ID" -- sh -c 'cd /work/build && timeout 120 ./driver < /dev/null > /work/out-pass1.txt 2>/work/err-pass1.txt; echo run_exit=$?' > "$E/pass1-run.log" 2>&1
grep -E '^run_exit=' "$E/pass1-run.log"
cp "$SCRATCH/out-pass1.txt" "$E/pass1-stdout.txt" || exit 1
cp "$SCRATCH/err-pass1.txt" "$E/pass1-stderr.txt" || true

echo "== run pass 2: clean extraction build, gfortran -O0, separate directory"
tools/sandbox.sh "$ID" -- sh -c 'export PATH=/work/env/bin:$PATH; rm -rf /work/pass2 && cp -r /work/pre/740 /work/pass2 && \
  cd /work/pass2 && sed -n "1,1789p" 740.f > src.f && gfortran -O0 -o driver src.f && \
  timeout 120 ./driver < /dev/null > /work/out-pass2.txt 2>/work/err-pass2.txt; echo run_exit=$?' > "$E/pass2-run.log" 2>&1
grep -E '^run_exit=' "$E/pass2-run.log"
cp "$SCRATCH/out-pass2.txt" "$E/pass2-stdout.txt" || exit 1
cp "$SCRATCH/err-pass2.txt" "$E/pass2-stderr.txt" || true

echo "== compare the two passes with the shipped c*** output block (minus its marker line)"
diff "$E/pass1-stdout.txt" <(tail -n +2 "$E/reference/output-block.txt") > "$E/diff-pass1-vs-reference.txt"; echo "pass1_diff_exit=$?"
diff "$E/pass2-stdout.txt" <(tail -n +2 "$E/reference/output-block.txt") > "$E/diff-pass2-vs-reference.txt"; echo "pass2_diff_exit=$?"
diff "$E/pass1-stdout.txt" "$E/pass2-stdout.txt" > "$E/diff-pass1-vs-pass2.txt"; echo "passes_diff_exit=$?"

echo "== value: the arrowhead STANDARD Frobenius norm printed by the shipped driver"
python3 -I - "$E/pass1-stdout.txt" "$E/pass2-stdout.txt" <<'PY' | tee "$E/values.txt"
import re, sys

def norm(path):
    lines = open(path, encoding="utf-8").read().splitlines()
    i = next(i for i, s in enumerate(lines) if "FACTORING AN ARROWHEAD MATRIX" in s)
    j = next(i for i in range(i, len(lines)) if "STANDARD FACTORIZATION RETURN VALUE" in lines[i])
    k = next(i for i in range(j, len(lines)) if "THE FROBENIUS NORM IS" in lines[i])
    m = re.search(r"([0-9]+\.[0-9]+D[+-][0-9]+)", lines[k])
    if not m or "LESS THAN" in lines[k]:
        raise SystemExit(f"no numeric Frobenius norm in {path}: {lines[k]!r}")
    return float(m.group(1).replace("D", "E"))

a, b = norm(sys.argv[1]), norm(sys.argv[2])
if a != b:
    raise SystemExit(f"passes disagree: {a} vs {b}")
print(f"VALUE arrowhead-standard-fnorm {a:.6g}")
PY
echo "== done; scratch at $SCRATCH"
