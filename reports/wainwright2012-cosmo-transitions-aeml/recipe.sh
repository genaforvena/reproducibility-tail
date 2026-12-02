#!/usr/bin/env bash
# Rebuild and rerun CPC AEML_v1_0 with the recorded Python 2 environment.
set -euo pipefail
ID=wainwright2012-cosmo-transitions-aeml
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
W=/mnt/mishe-scratch/reproducibility-tail/$ID
ZIP_SHA=519cf4670278ffe673d879c7c8da03162ae4ab56ca42c39109682cdd69c4d3d4
TAR_SHA=27a9cc5c0c2f7cb8cd870e2add175cf5031aad88141dba961af6ab1e01f53d42
MINICONDA_SHA=b820dde1a0ba868c4c948fe6ace7300a252b33b5befd078a15d4a017476b8979
LOG="${LOG:-$root/reports/$ID/evidence/recipe-run.log}"
rm -rf "$W"
mkdir -p "$W"
cp "$here/evidence/conda-explicit.txt" "$W/conda-explicit.txt"
cp "$here/evidence/requirements-py27.txt" "$W/requirements-py27.txt"
cp "$here/impl/compatibility.py" "$W/compatibility.py"
cp "$here/impl/run_patched.py" "$W/driver_patched.py"
cd "$root"
exec > >(tee "$LOG") 2>&1

echo '== fetch and verify registered CPC archive'
tools/sandbox.sh --fetch "$ID" -- sh -c "curl -fL --connect-timeout 20 --max-time 120 -o /work/AEML_v1_0.zip https://data.mendeley.com/public-api/zip/rrcnrp3dkx/download/1 && echo '$ZIP_SHA  /work/AEML_v1_0.zip' | sha256sum -c - && unzip -p /work/AEML_v1_0.zip '*/aeml_v1_0.tar.gz' > /work/aeml_v1_0.tar.gz && echo '$TAR_SHA  /work/aeml_v1_0.tar.gz' | sha256sum -c -" || { echo ARCHIVE-FETCH-FAILED; exit 1; }

echo '== install pinned Python 2 environment inside fetch sandbox'
tools/sandbox.sh --fetch "$ID" -- sh -c "unset PYTHONPATH; curl -fL --connect-timeout 20 --max-time 180 https://repo.anaconda.com/miniconda/Miniconda2-py27_4.8.3-Linux-x86_64.sh -o /work/miniconda2.sh && echo '$MINICONDA_SHA  /work/miniconda2.sh' | sha256sum -c - && bash /work/miniconda2.sh -b -p /work/miniconda2 && /work/miniconda2/bin/conda create -y -p /work/py2 --file /work/conda-explicit.txt && /work/py2/bin/pip install --no-deps -r /work/requirements-py27.txt && /work/miniconda2/bin/conda list --explicit -p /work/py2 && /work/py2/bin/pip freeze" || { echo ENV-INSTALL-FAILED; exit 1; }

echo '== extract, compatibility patch, and authors\x27 README computation (network disabled)'
tools/sandbox.sh "$ID" -- sh -c 'mkdir -p /work/src && tar -xzf /work/aeml_v1_0.tar.gz -C /work/src --exclude="__MACOSX" && python3 /work/compatibility.py /work/src/CosmoTransitions_package_v1.0.1 && PYTHONPATH=/work/src/CosmoTransitions_package_v1.0.1 /work/py2/bin/python /work/driver_patched.py' || { echo RUN-FAILED; exit 1; }
