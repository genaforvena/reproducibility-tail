#!/usr/bin/env bash
# Rebuild and rerun Netlib Y12M's shipped class-d n=600 sample.
set -euo pipefail
ID=y12m-class-d-n600-error
root="$(cd "$(dirname "$0")/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR="/mnt/mishe-scratch/reproducibility-tail/$ID"
rm -rf "$SCR"
mkdir -p "$SCR"
cp "$E/environment-lock.txt" "$SCR/environment-lock.txt"

# Fetch only registered public source files and the pinned compiler tool.
tools/sandbox.sh --fetch "$ID" -- bash -c 'set -e
mkdir -p /work/source
base=https://netlib.org/y12m
curl -fsSL "$base/ex/maind.f" -o /work/source/maind.f
curl -fsSL "$base/ex/maind.d" -o /work/source/maind.d
curl -fsSL "$base/ex/matrd1.f" -o /work/source/matrd1.f
curl -fsSL "$base/ex/matre1.f" -o /work/source/matre1.f
for f in y12mae.f y12mbe.f y12mce.f y12mde.f y12cck.f; do curl -fsSL "$base/$f" -o "/work/source/$f"; done
test "$(sha256sum /work/source/y12mae.f | cut -d " " -f1)" = 151fa17b538ce3aa2621dc25c9a5834e34d4440148a3d45bad4e2de9042826c7
test "$(sha256sum /work/source/maind.f | cut -d " " -f1)" = 7ed6077296dd531e176e09a252adf6a868117402f28ac61ced25afde3f723525
test "$(sha256sum /work/source/matrd1.f | cut -d " " -f1)" = 110d13f9dcf7e6b08b3cc1a0519d71a04284d891034cb48a9ae594442cc20a86
test "$(sha256sum /work/source/maind.d | cut -d " " -f1)" = 88f4e154a55935f1635cfee6381b4789342e6a92117881d80e1f50fa26a1bbaa
curl -fsSL https://micro.mamba.pm/api/micromamba/linux-64/latest -o /work/micromamba.tar.bz2
tar -xjf /work/micromamba.tar.bz2 -C /work bin/micromamba
/work/bin/micromamba create -y -p /work/env -f /work/environment-lock.txt
/work/env/bin/x86_64-conda-linux-gnu-gfortran --version
'

# The old driver calls nonstandard ITIME only to print elapsed time. The
# compatibility routine returns zero and does not participate in the solve.
cp "$root/reports/$ID/impl/itime.f" "$SCR/itime.f"
tools/sandbox.sh "$ID" -- bash -c 'set -e
cp /work/source/* /work/
cd /work
/work/env/bin/x86_64-conda-linux-gnu-gfortran -std=legacy -fallow-argument-mismatch maind.f y12mae.f y12mbe.f y12mce.f y12mde.f matrd1.f matre1.f y12cck.f itime.f -o maind
mkdir -p /work/run1 /work/run2
cd /work/run1
printf "1 600 600 600 4 44 204\\n" | /work/bin/micromamba run -p /work/env /work/maind > /work/pass1.out
cd /work/run2
printf "1 600 600 600 4 44 204\\n" | /work/bin/micromamba run -p /work/env /work/maind > /work/pass2.out
cmp /work/pass1.out /work/pass2.out
cp /work/pass1.out /work/pass2.out /work/
'
cp "$SCR/pass1.out" "$E/pass1.log"
cp "$SCR/pass2.out" "$E/pass2.log"
VALUE="$(awk '/the largest error is:/ {print $NF; exit}' "$E/pass1.log")"
test -n "$VALUE"
echo "VALUE class_d_n600_c4_max_error $VALUE"
