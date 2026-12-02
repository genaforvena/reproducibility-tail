#!/usr/bin/env bash
set -euo pipefail
ID=buehler2014-chaplin-aetc
URL=https://data.mendeley.com/public-api/zip/74h9fv54w2/download/1
ARCHIVE_SHA=85b5854b9e5409442e2d1d7de548a763e59559fe0155b006beb818c1cc08de24
MM_SHA=701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd
ENV_SHA=534454f955577a5e1983a8f2b411bd2672ba1f8fff26cc1271581a85e6681b75
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
root="$(cd "$(dirname "$0")/../.." && pwd)"
E="$root/reports/$ID/evidence"
cd "$root"
mkdir -p "$E"
exec > >(tee "$E/recipe-run.log") 2>&1

echo '== stage pinned micromamba and explicit Fortran environment'
echo "$MM_SHA  $E/micromamba" | sha256sum -c -
echo "$ENV_SHA  $E/environment.explicit.txt" | sha256sum -c -
cat "$E/micromamba" | tools/sandbox.sh "$ID" -- sh -c 'mkdir -p /work/bin; cat > /work/bin/micromamba; chmod +x /work/bin/micromamba'
cat "$E/environment.explicit.txt" | tools/sandbox.sh "$ID" -- sh -c 'cat > /work/environment.explicit'

echo '== fetch and verify the CPC source archive inside the fetch sandbox'
tools/sandbox.sh --fetch "$ID" -- sh -c "set -e; rm -rf /work/source /work/install /work/env /work/mamba; curl -fsSL '$URL' -o /work/dataset.zip; unzip -p /work/dataset.zip '*/aetc_v1_0.tar.gz' > /work/aetc_v1_0.tar.gz; echo '$ARCHIVE_SHA  /work/aetc_v1_0.tar.gz' | sha256sum -c -; mkdir -p /work/source; tar -xzf /work/aetc_v1_0.tar.gz -C /work/source"

echo '== install the pinned toolchain in the fetch sandbox'
tools/sandbox.sh --fetch "$ID" -- sh -c 'set -e; MAMBA_ROOT_PREFIX=/work/mamba /work/bin/micromamba create -y -q -p /work/env --file /work/environment.explicit; /work/bin/micromamba --version; /work/env/bin/x86_64-conda-linux-gnu-gfortran --version'

echo '== source manifest immediately after unpack and before any patch'
python3 tools/verify_sources.py manifest "$SCR/source/final_chaplin/chaplin-1.2" > "$E/manifest.pre"

echo '== no source patch; sh invokes the non-executable shipped configure script'
echo '== source manifest after workaround and immediately before build'
python3 tools/verify_sources.py manifest "$SCR/source/final_chaplin/chaplin-1.2" > "$E/manifest.mid"

echo '== build commands from the authors’ README'
tools/sandbox.sh "$ID" -- sh -c 'set -e; export PATH=/work/env/bin:$PATH F77=x86_64-conda-linux-gnu-gfortran FC=x86_64-conda-linux-gnu-gfortran; cd /work/source/final_chaplin/chaplin-1.2; sh ./configure --prefix=/work/install'
tools/sandbox.sh "$ID" -- sh -c 'set -e; export PATH=/work/env/bin:$PATH F77=x86_64-conda-linux-gnu-gfortran FC=x86_64-conda-linux-gnu-gfortran; cd /work/source/final_chaplin/chaplin-1.2; make -j2'
tools/sandbox.sh "$ID" -- sh -c 'set -e; export PATH=/work/env/bin:$PATH F77=x86_64-conda-linux-gnu-gfortran FC=x86_64-conda-linux-gnu-gfortran; cd /work/source/final_chaplin/chaplin-1.2; make install'

echo '== source manifest after the authors’ build'
python3 tools/verify_sources.py manifest "$SCR/source/final_chaplin/chaplin-1.2" > "$E/manifest.post"
python3 tools/verify_sources.py record --repo . --id "$ID" --pre "$E/manifest.pre" --mid "$E/manifest.mid" --post "$E/manifest.post" --command 'sh ./configure --prefix=/work/install' --command 'make -j2' --command 'make install'

echo '== compile and run the authors’ CPC sample test, then evaluate the registered value'
cat "$root/reports/$ID/impl/claim.f" | tools/sandbox.sh "$ID" -- sh -c 'cat > /work/claim.f'
tools/sandbox.sh "$ID" -- sh -c 'set -e; export PATH=/work/env/bin:$PATH LD_LIBRARY_PATH=/work/install/lib; cd /work/source/final_chaplin; x86_64-conda-linux-gnu-gfortran -o chaplintest chaplintest.f -L/work/install/lib -lchaplin; ./chaplintest > /work/original-test.log; test "$(grep -c "HPL[1-4](" /work/original-test.log)" -eq 720; cd /work; x86_64-conda-linux-gnu-gfortran -o claim claim.f -L/work/install/lib -lchaplin; ./claim > /work/claim-1.log; ./claim > /work/claim-2.log; v1=$(awk "/VALUE hpl4_real/{print \$NF}" /work/claim-1.log); v2=$(awk "/VALUE hpl4_real/{print \$NF}" /work/claim-2.log); test "$v1" = "$v2"; echo "pass1=$v1 pass2=$v2"; echo "VALUE hpl4_real $v2"'
