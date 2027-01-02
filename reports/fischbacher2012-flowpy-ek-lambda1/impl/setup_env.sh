#!/usr/bin/env bash
# Build the Python 2.7 environment for FlowPy inside the scratch directory, as run in
# the rerun (2027-01-02). Network is needed only for the conda and pip steps: run this
# under tools/sandbox.sh --fetch. Run from the scratch root, not from the repository.
# Pins resolved: python 2.7.15, numpy 1.11.3, scipy 0.17.1 (np111py27_blas_openblas_205),
# libgfortran 3.0.0 (scipy 0.17.1 links libgfortran.so.3), SimpleParse 2.2.4 from the
# arXiv source tree. The scipy build is the reason: scipy >= 0.19 rejects interp1d kind=4
# ("Odd degree for now only"), and FlowPy's default interpolation_kind is 4.
set -euo pipefail
export MAMBA_ROOT_PREFIX="$PWD/mamba"
./bin/micromamba create -y -p "$PWD/py2b" -c conda-forge "python=2.7" "scipy=0.17.1" "numpy=1.11"
./bin/micromamba install -y -p "$PWD/py2b" -c conda-forge "libgfortran=3"
cp -r "$PWD/py2/lib/python2.7/site-packages/simpleparse" "$PWD/py2b/lib/python2.7/site-packages/"
