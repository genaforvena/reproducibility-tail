#!/usr/bin/env bash
# Rebuilds and reruns hansen1994-toeplitz-729-trench-psteps: Netlib TOMS 729 (Hansen & Chan), dsytst, the
# symmetric Toeplitz extended Levinson solver dsyte2 (PMAX=2) on the N=2048 Trench (1989) KMS matrix, case 3.
# Registered value: PSTEPS = 683, exact (tol 0). Everything that runs code goes through tools/sandbox.sh.
#
# Fetch (in the sandbox, with network): micromamba + conda-forge gfortran, then https://netlib.org/toms/729.gz
# (sha256 must equal the registered archive hash). The archive is one text file holding README, sample output and
# code; impl/extract_units.py keeps the code units and drops the dgetst program.
#
# Basis: patched. The archive's timing function calls etime(it) with a scalar, which gfortran rejects (the authors'
# placeholder: "Put your local timing function here"). impl/timing.f replaces it with cpu_time. Timing does not
# affect PSTEPS. The original attempt (archive timing function, no patch) is logged in evidence/original-attempt.log.
set -uo pipefail
ID=hansen1994-toeplitz-729-trench-psteps
EXPECT_SHA=5fb9dea1b776bc4ff883cdc7ba13a931c987f1bfbe777fd54a5f74bdcce78244
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
I="$root/reports/$ID/impl"
mkdir -p "$E"
cd "$root"
SCRATCH=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$SCRATCH/impl" && cp "$I/extract_units.py" "$I/timing.f" "$SCRATCH/impl/"
LOG="${LOG:-$E/recipe-run.log}"
exec > >(tee "$LOG") 2>&1

echo "== fetch: micromamba + gfortran (conda-forge) and Netlib 729.gz, hash checked against the registered archive"
tools/sandbox.sh --fetch "$ID" -- bash -c "set -e; cd /work; mkdir -p bin src build; \
  if [ ! -x /work/env/bin/gfortran ]; then \
    curl -fsSL https://micro.mamba.pm/api/micromamba/linux-64/latest -o mm.tar.bz2; \
    tar -xjf mm.tar.bz2 bin/micromamba -C /work; \
    ./bin/micromamba create -y -r /work/mmroot -p /work/env -c conda-forge gfortran; fi; \
  curl -fsSL https://netlib.org/toms/729.gz -o src/729.gz; \
  echo sha256=\$(sha256sum src/729.gz | cut -d' ' -f1); echo expected=$EXPECT_SHA; \
  test \"\$(sha256sum src/729.gz | cut -d' ' -f1)\" = $EXPECT_SHA; gunzip -c src/729.gz > src/729.txt; \
  echo fetched_ok" > "$E/fetch.log" 2>&1 || { echo "FETCH-FAILED"; cat "$E/fetch.log"; exit 1; }
cat "$E/fetch.log"

echo "== G1 original attempt: archive timing function, no patch"
tools/sandbox.sh "$ID" -- bash -c "set -u; cd /work/build && python3 -I /work/impl/extract_units.py /work/src/729.txt - original.f && \
  /work/env/bin/gfortran -O -std=legacy -ffixed-line-length-none -o dsytst_original original.f; echo gfortran_exit=\$?" > "$E/original-attempt.log" 2>&1
cat "$E/original-attempt.log" | tail -4

echo "== patched build (timing.f replaces the archive's placeholder timing function)"
tools/sandbox.sh "$ID" -- bash -c "set -e; cd /work/build && python3 -I /work/impl/extract_units.py /work/src/729.txt /work/impl/timing.f units.f && \
  /work/env/bin/gfortran -O -std=legacy -ffixed-line-length-none -o dsytst units.f; echo build_exit=\$?" > "$E/build.log" 2>&1
tail -3 "$E/build.log"

echo "== run dsytst (no input; output in run.log)"
tools/sandbox.sh "$ID" -- bash -c "cd /work/build && ./dsytst > run.log 2>&1; echo run_exit=\$?; cp run.log /work/build/run-copy.log" > "$E/run-exit.log" 2>&1
cp "$SCRATCH/build/run.log" "$E/run.log" 2>/dev/null || true
cat "$E/run-exit.log"

# Trench block: the symmetric KMS section's case 3 row at N=2048 (PSTEPS column)
echo "== value"
python3 -I - "$E/run.log" <<'PY'
import re, sys
text = open(sys.argv[1], encoding="latin-1").read()
i = text.find("Trench")
if i < 0:
    print("no Trench block in output"); sys.exit(0)
block = text[i:]
m = re.search(r"^\s*2048\s+3\s+\S+\s+\S+\s+\S+\s+(\d+)\s", block, re.M)
if not m:
    print("no N=2048 case-3 PSTEPS row found"); sys.exit(0)
print(f"VALUE trench_n2048_dsyte2_psteps {m.group(1)}")
PY
