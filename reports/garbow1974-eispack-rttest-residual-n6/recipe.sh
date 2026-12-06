#!/usr/bin/env bash
# Rebuild and run the original Netlib EISPACK real-tridiagonal test in the sandbox.
set -euo pipefail
export SANDBOX_WALL_SECONDS=600
ID=garbow1974-eispack-rttest-residual-n6
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$root/reports/$ID/evidence"
LOG="${LOG:-$E/recipe-run.log}"
mkdir -p "$E"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo '== fetch published EISPACK sources, test driver, input and reference; install pinned conda-forge Fortran toolchain'
tools/sandbox.sh --fetch "$ID" -- bash -c 'set -eu; rm -rf /work/rebuild; mkdir -p /work/rebuild/netlib /work/rebuild/bin; cd /work/rebuild/netlib; curl -fsSL --max-time 30 https://netlib.org/eispack/ -o index.html; python3 -c '\''import re; t=open("index.html",encoding="utf-8").read(); fs=sorted(set(f for f in re.findall(r"href=\"([^\"]+\.f)\"",t) if not f.startswith("/"))); open("sources.txt","w").write("\n".join(fs)+"\n"); print("direct library sources:",len(fs))'\''; xargs -P 8 -a sources.txt -I{} curl -fsS --max-time 30 "https://netlib.org/eispack/{}" -o {}; for f in cdiv.f csroot.f epslon.f pythag.f; do curl -fsSL --max-time 30 "https://netlib.org/eispack/$f" -o "$f"; done; for pair in "rttest.f:rttest.f" "rt.d:rt.d" "rt.l:rt.l" "file39:FILE39" "file40:FILE40"; do src=${pair%%:*}; dst=${pair#*:}; curl -fsSL --max-time 30 "https://netlib.org/eispack/ex/$src" -o "$dst"; done; echo "89b4ff75445580778db395c6598577de4a4e9e1ec87b77ec824a88fe6c49ec09  rttest.f" | sha256sum -c -; echo "ad651c9e7486ad73200f4c2e7b5d77b91d3ab1ff203af9297c079cbf07b9c602  rt.d" | sha256sum -c -; curl -fsSL --max-time 60 https://micro.mamba.pm/api/micromamba/linux-64/latest -o /tmp/micromamba.tar.bz2; tar -xjf /tmp/micromamba.tar.bz2 -C /tmp bin/micromamba; cp /tmp/bin/micromamba /work/rebuild/bin/micromamba; echo "701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd  /work/rebuild/bin/micromamba" | sha256sum -c -; MAMBA_ROOT_PREFIX=/work/rebuild/mamba /work/rebuild/bin/micromamba create -y -q -p /work/rebuild/gfortran-env -c conda-forge gfortran_linux-64=16.2.0=hf502a2e_4; /work/rebuild/bin/micromamba run -p /work/rebuild/gfortran-env x86_64-conda-linux-gnu-gfortran --version | head -1; /work/rebuild/bin/micromamba list --explicit -p /work/rebuild/gfortran-env; sha256sum *.f > /work/rebuild/netlib/source-sha256.txt' > "$E/fetch.log" 2>&1 || { cat "$E/fetch.log"; exit 1; }
cat "$E/fetch.log"

echo '== compile original Netlib driver and run with networking disabled'
tools/sandbox.sh "$ID" -- bash -c 'set -eu; cd /work/rebuild/netlib; /work/rebuild/bin/micromamba run -p /work/rebuild/gfortran-env x86_64-conda-linux-gnu-gfortran -std=legacy -fallow-argument-mismatch -fno-automatic -O2 *.f -o rttest > build.log 2>&1; ./rttest > run.log; sha256sum run.log rttest; line=$(grep -m1 -E "^[[:space:]]*6[[:space:]]+0[[:space:]]" run.log); set -- $line; value=$3; test -n "$value"; printf "VALUE EISPACK TQL2 residual statistic, order 6 %s\\n" "$value"; cp run.log /work/rebuild/run.log; cp build.log /work/rebuild/build.log; cp source-sha256.txt /work/rebuild/source-sha256.txt' > "$E/run.log" 2>&1 || { cat "$E/run.log"; exit 1; }
cat "$E/run.log"
