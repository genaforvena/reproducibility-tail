#!/usr/bin/env bash
# Rebuilds and reruns the registered claim for berry1999-modified-shepard-798
# (ACM TOMS 798; https://www.netlib.org/toms/798.gz). All fetching and all
# execution of the authors' code go through tools/sandbox.sh.
#
# G1: the authors' documented g++ build fails on obsolete headers; the log is
# kept in evidence/original-attempt-build.txt. G2: three header shims in impl/
# restore pre-ISO C++ headers and command-line flags skip the obsolete libgxx
# resource.h; one source line is patched because the authors' TFUN3 definition
# repeats the parameter name DUM three times (the header declares them unnamed
# and the body never uses them). No numerical statement changes. The shipped
# C++/Test12.nc.uu decodes to the reference netCDF file.
set -uo pipefail
ID=berry1999-modified-shepard-798
URL=https://www.netlib.org/toms/798.gz
EXPECT=2fc5f308abfb5c838fe56236cc324382bbd543a2176c7a2a71df4e4350e2c798
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E"
cd "$root"

echo "== fetch: 798.gz (sha256 checked) and unpack the authors' shar"
tools/sandbox.sh --fetch "$ID" -- bash -c "set -e; test -s /work/798.gz || curl -fsSL -o /work/798.gz '$URL'; echo '$EXPECT  /work/798.gz' | sha256sum -c - > /work/archive-sha256-check.txt; cat /work/archive-sha256-check.txt; gunzip -c /work/798.gz > /work/798.shar; rm -rf /work/unpack; mkdir -p /work/unpack; cd /work/unpack; sh /work/798.shar > /work/shar-unpack.txt 2>&1; echo shar_exit=0" || exit 1
cp "$SCR/archive-sha256-check.txt" "$E/archive-sha256-check.txt"
grep -q ': OK' "$SCR/archive-sha256-check.txt" || { echo "archive sha256 mismatch"; exit 1; }
python3 -I tools/verify_sources.py manifest "$SCR/unpack/C++" > "$E/manifest.pre" || { echo manifest.pre failed; exit 1; }

echo "== G1 original attempt: authors' documented build, unmodified sources"
tools/sandbox.sh "$ID" -- bash -c "cd /work/unpack/C++; g++ -O2 -o /work/interpo-original main.cc Interp.cc Net.cc -lnetcdf > /work/original-attempt-build.txt 2>&1; echo build_exit=\$? >> /work/original-attempt-build.txt" || exit 1
cp "$SCR/original-attempt-build.txt" "$E/original-attempt-build.txt"
grep -q 'build_exit=1' "$E/original-attempt-build.txt" || { echo "unexpected original build result"; exit 1; }

echo "== patch: header shims outside the authors' tree plus one unused-dummy rename"
rm -rf "$SCR/impl-include"; cp -r "$here/impl/include" "$SCR/impl-include" || exit 1
tools/sandbox.sh "$ID" -- bash -c 'set -e; cd /work/unpack/C++; cp -r /work/impl-include /work/include; sed -i "1649s/float DUM,float DUM,float DUM/float DUM1,float DUM2,float DUM3/" Interp.cc; echo patch_exit=0' || exit 1
python3 -I tools/verify_sources.py manifest "$SCR/unpack/C++" > "$E/manifest.mid" || { echo manifest.mid failed; exit 1; }

echo "== build and run the patched authors' program"
tools/sandbox.sh "$ID" -- bash -c 'set -e; cd /work/unpack/C++; g++ -O2 -std=gnu++98 -fpermissive -I/work/include -D__libgxx_sys_resource_h -include sys/resource.h -o /work/interpo main.cc Interp.cc Net.cc -lnetcdf > /work/patched-build.txt 2>&1; echo build_exit=0; mkdir -p /work/run; cd /work/run; cp /work/unpack/C++/DATA.test /work/unpack/C++/input.3d.test .; /work/interpo < input.3d.test > stdout.txt 2> stderr.txt || echo run_exit_at_end=$? >> stderr.txt; echo run_finished' || exit 1
python3 -I tools/verify_sources.py manifest "$SCR/unpack/C++" > "$E/manifest.post" || { echo manifest.post failed; exit 1; }
python3 -I tools/verify_sources.py record --repo . --id "$ID" --pre "$E/manifest.pre" --mid "$E/manifest.mid" --post "$E/manifest.post" --command 'g++ -O2 -std=gnu++98 -fpermissive -I/work/include -D__libgxx_sys_resource_h -include sys/resource.h -o /work/interpo main.cc Interp.cc Net.cc -lnetcdf' > "$E/record.txt" 2>&1; echo record_exit=$?; cat "$E/record.txt"
cp "$SCR/patched-build.txt" "$E/patched-build.txt"
cp "$SCR/run/stdout.txt" "$E/run-stdout.txt"
cp "$SCR/run/stderr.txt" "$E/run-stderr.txt"
cp "$SCR/run/Test12.nc" "$E/Test12.nc"
cp "$SCR/unpack/C++/Test12.nc.uu" "$E/Test12.nc.uu"

echo "== compare produced netCDF value with the shipped reference artifact"
python3 - "$E" <<'PY'
import struct, hashlib, sys
E=sys.argv[1]
b=open(E+'/Test12.nc','rb').read()
v=struct.unpack('>f', b[112+421*4:116+421*4])[0]
out=bytearray()
for line in open(E+'/Test12.nc.uu').read().splitlines()[1:]:
    if line in ('end',''): continue
    n=(ord(line[0])-32)&63
    vals=[((ord(c)-32)&63) for c in line[1:]]
    for i in range(0,len(vals),4):
        q=vals[i:i+4]+[0]*(4-len(vals[i:i+4]))
        w=(q[0]<<18)|(q[1]<<12)|(q[2]<<6)|q[3]
        out += bytes([(w>>16)&255,(w>>8)&255,w&255][:max(0,n)])
        n -= 3
out=bytes(out)
h=hashlib.sha256(out).hexdigest()
open(E+'/Test12.nc.reference','wb').write(out)
assert h=='b02ebe0656c539a2fd6cd5bfae5ca7f6235baa1e4c942840e0c170e563881d51'
assert len(b)==len(out)==32112
print('VALUE modified_shepard_var1_2_2_2 %.15g' % v)
PY
