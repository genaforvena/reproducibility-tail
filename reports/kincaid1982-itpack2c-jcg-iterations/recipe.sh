#!/usr/bin/env bash
# Rebuild ITPACK 2C and run the paper's printed four-variable JCG example.
set -euo pipefail
ID=kincaid1982-itpack2c-jcg-iterations
URL=https://www.netlib.org/itpack
SHA_SRC=3f8a174c2e2c58884e8c5f4e91277793dcfb15629949d85dc4ea3487247c2e92
SHA_TEST=cded578e1fba94340ccd09152b43fb7a85985b12abe1be20decdee8638051323
SHA_MM=9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
E="$root/reports/$ID/evidence"
mkdir -p "$E"
exec > >(tee "$E/recipe-run.log") 2>&1

# Recreate the scratch tree and stage only the two report-owned implementation files.
rm -rf "$SCR"
mkdir -p "$SCR/impl"
cp "$here/impl/jcg-example.f" "$here/impl/etime.f" "$SCR/impl/"
cp "$E/environment.explicit.txt" "$SCR/environment.explicit.txt"

echo '== fetch and verify authors source, then install the locked compiler environment'
tools/sandbox.sh --fetch "$ID" -- bash -c "set -euo pipefail
  cd /work; mkdir -p src bin
  cd src
  curl -fsSL '$URL/src2c.f' -o src2c.f
  curl -fsSL '$URL/tst2c.f' -o tst2c.f
  printf '%s  %s\\n' '$SHA_SRC' src2c.f '$SHA_TEST' tst2c.f | sha256sum -c -
  cd /work
  curl -fsSL https://micro.mamba.pm/api/micromamba/linux-64/latest -o mm.tar.bz2
  printf '%s  %s\\n' '$SHA_MM' mm.tar.bz2 | sha256sum -c -
  tar -xjf mm.tar.bz2 -C bin --strip-components=1 bin/micromamba
  MAMBA_ROOT_PREFIX=/work/mamba ./bin/micromamba create -y -q -p /work/fortran -f /work/environment.explicit.txt
  /work/fortran/bin/x86_64-conda-linux-gnu-gfortran --version | head -1" > "$E/recipe-fetch.log" 2>&1
cat "$E/recipe-fetch.log"

# G2 manifests: immediately after the authors' source is unpacked, then after adding our two helpers.
python3 -I tools/verify_sources.py manifest "$SCR/src" > "$SCR/manifest.pre"
cp "$SCR/impl/jcg-example.f" "$SCR/impl/etime.f" "$SCR/src/"
python3 -I tools/verify_sources.py manifest "$SCR/src" > "$SCR/manifest.mid"

echo '== G1, attempt the authors full source and test driver untouched'
if tools/sandbox.sh "$ID" -- bash -c 'set -euo pipefail; cd /work; mkdir -p original; cd original; /work/fortran/bin/x86_64-conda-linux-gnu-gfortran -std=legacy -fallow-argument-mismatch ../src/src2c.f ../src/tst2c.f -o itptst' > "$E/recipe-original-attempt.log" 2>&1; then
  echo 'authors test driver compiled; running it'
  tools/sandbox.sh "$ID" -- bash -c 'cd /work/original; ./itptst' >> "$E/recipe-original-attempt.log" 2>&1
else
  echo 'authors test driver did not compile; retained diagnostic above'
fi

echo '== two clean paper-example builds using the paper-transcribed driver and ETIME shim'
tools/sandbox.sh "$ID" -- bash -c 'set -euo pipefail; cd /work; for pass in 1 2; do mkdir -p build-pass$pass; cd build-pass$pass; /work/fortran/bin/x86_64-conda-linux-gnu-gfortran -std=f95 -fallow-argument-mismatch ../src/src2c.f ../src/jcg-example.f ../src/etime.f -o jcg; ./jcg > run.out; cp run.out /work/run-pass$pass.out; cd /work; done'
python3 -I tools/verify_sources.py manifest "$SCR/src" > "$SCR/manifest.post"
python3 -I tools/verify_sources.py record --repo "$root" --id "$ID" --pre "$SCR/manifest.pre" --mid "$SCR/manifest.mid" --post "$SCR/manifest.post" \
  --command '/work/fortran/bin/x86_64-conda-linux-gnu-gfortran -std=f95 -fallow-argument-mismatch ../src/src2c.f ../src/jcg-example.f ../src/etime.f -o jcg' > "$E/source-record.log" || record_status=$?
cat "$E/source-record.log"
test "${record_status:-0}" -eq 2

tools/sandbox.sh "$ID" -- cat /work/run-pass1.out > "$E/run-pass1.txt"
tools/sandbox.sh "$ID" -- cat /work/run-pass2.out > "$E/run-pass2.txt"
extract_count() { awk '/JCG  HAS CONVERGED IN/ {count=$(NF-1)} END {if (count=="") exit 1; print count}' "$1"; }
v1="$(extract_count "$E/run-pass1.txt")"
v2="$(extract_count "$E/run-pass2.txt")"
test "$v1" = "$v2"
test "$v1" = 2
printf 'VALUE JCG iteration count %s\n' "$v1" | tee "$E/values.txt"
echo "Both clean sandbox runs converged in $v1 iterations."
