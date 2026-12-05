#!/usr/bin/env bash
# Rebuild FDLIBM 5.3 and rerun the shipped README Example 2 for the registered
# IEEE-mode y0(1e300) reference. All author-code execution stays in sandbox.sh.
set -euo pipefail
ID=fdlibm2002-y0-large-argument-ieee
URL=https://www.validlab.com/software/fdlibm53.tar.gz
SHA=9e2c9c1601039d55da2ae0c5d9d2b5d88a3bc877e6ac9bff781c1f60c4faec99
root="$(cd "$(dirname "$0")/../.." && pwd)"
E="$root/reports/$ID/evidence"
SCR="/mnt/mishe-scratch/reproducibility-tail/$ID"
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E" "$SCR"
cd "$root"
exec > >(tee "$LOG") 2>&1

# Fetch only the registered public source archive; no code runs in fetch mode.
tools/sandbox.sh --fetch "$ID" -- sh -c 'set -e; curl -fsSL -o /work/fdlibm53.tar.gz https://www.validlab.com/software/fdlibm53.tar.gz; actual=$(sha256sum /work/fdlibm53.tar.gz | cut -d " " -f1); test "$actual" = 9e2c9c1601039d55da2ae0c5d9d2b5d88a3bc877e6ac9bff781c1f60c4faec99; printf "sha256 verified %s\\n" "$actual"' > "$E/fetch.log" 2>&1
cat "$E/fetch.log"

# Extract the archive in the no-network sandbox. The only new file is the
# author's example2 snippet copied verbatim from README Example 2.
tools/sandbox.sh "$ID" -- sh -c 'set -e; rm -rf /work/tree /work/g1; rm -f /work/README; mkdir -p /work/tree; tar --no-same-owner -xzf /work/fdlibm53.tar.gz -C /work/tree; cp /work/tree/fdlibm53/README /work/README'
cat > "$SCR/example2.c" <<'C'
#include "fdlibm.h"
main()
{
        double y0();
        _LIB_VERSION =  _IEEE_;
        printf("IEEE: y0(1e300) = %1.20e\n",y0(1e300));
        _LIB_VERSION = _XOPEN_;
        printf("XOPEN y0(1e300) = %1.20e\n",y0(1e300));
        _LIB_VERSION = _POSIX_;
        printf("POSIX y0(1e300) = %1.20e\n",y0(1e300));
        _LIB_VERSION = _SVID_;
        printf("SVID  y0(1e300) = %1.20e\n",y0(1e300));
        exit(0);
}
C
# Stage the README driver outside the authors' source tree.
tools/sandbox.sh "$ID" -- cat /work/README > "$E/README"
cp "$SCR/example2.c" "$E/example2.c"

# The pre manifest is immediately after unpacking, before the G1 attempt or
# portability build flags.
python3 -I tools/verify_sources.py manifest "$SCR/tree/fdlibm53" > "$E/manifest.pre"

# G1: author's documented multi-standard build and example, with no portability
# or compiler-workaround flags. Build in a separate copy so it cannot change
# the source manifests for the patched build.
tools/sandbox.sh "$ID" -- sh -c 'set -e; cp -a /work/tree/fdlibm53 /work/g1; cp /work/example2.c /work/g1/example2.c; cd /work/g1; make "CFLAGS = -D_IEEE_MODE"; cc example2.c libm.a -o example2; ./example2; nm example2 | grep " y0$" || true' > "$E/original-attempt-g1.log" 2>&1
cat "$E/original-attempt-g1.log"

# G2 proof: three source manifests surround the build-only portability flags.
# Patch step: no source edit. The README requires __LITTLE_ENDIAN on 386/486;
# GCC's y0 builtin is disabled for the README driver so it calls FDLIBM.
python3 -I tools/verify_sources.py manifest "$SCR/tree/fdlibm53" > "$E/manifest.mid"
# These exact commands are recorded by verify_sources.py and must stay between
# manifest.mid and manifest.post.
tools/sandbox.sh "$ID" -- make -C /work/tree/fdlibm53 "CFLAGS = -D_IEEE_MODE -D__LITTLE_ENDIAN" > "$E/build.log" 2>&1
cat "$E/build.log"
tools/sandbox.sh "$ID" -- cc -fno-builtin-y0 -I/work/tree/fdlibm53 /work/example2.c /work/tree/fdlibm53/libm.a -o /work/example2 >> "$E/build.log" 2>&1
python3 -I tools/verify_sources.py manifest "$SCR/tree/fdlibm53" > "$E/manifest.post"
python3 tools/verify_sources.py record --repo . --id "$ID" --pre "$E/manifest.pre" --mid "$E/manifest.mid" --post "$E/manifest.post" \
  --command 'make -C /work/tree/fdlibm53 "CFLAGS = -D_IEEE_MODE -D__LITTLE_ENDIAN"' \
  --command 'cc -fno-builtin-y0 -I/work/tree/fdlibm53 /work/example2.c /work/tree/fdlibm53/libm.a -o /work/example2'

# Two independent runs of the patched binary, each in a fresh run directory.
tools/sandbox.sh "$ID" -- sh -c 'set -e; nm /work/example2 | grep " y0$"; mkdir -p /work/run1; cd /work/run1; /work/example2' > "$E/pass1.log" 2>&1
tools/sandbox.sh "$ID" -- sh -c 'set -e; mkdir -p /work/run2; cd /work/run2; /work/example2' > "$E/pass2.log" 2>&1
cat "$E/pass1.log"
cat "$E/pass2.log"
VALUE="$(awk '/^IEEE: y0\(1e300\)/ {print $NF; exit}' "$E/pass1.log")"
test -n "$VALUE"
echo "VALUE ieee_y0_1e300 $VALUE"
