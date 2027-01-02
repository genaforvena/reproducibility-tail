#!/usr/bin/env bash
# Build everything the FlowPy run needs, from nothing, inside the scratch directory.
# recipe.sh runs this under `tools/sandbox.sh --fetch` (network) when the environment is
# absent, so `tools/replay.py` (which wipes the scratch directory first) can rebuild it.
# Run as /work/prepare.sh: the sandbox's /work is the paper's scratch directory.
#
# Produces: /work/bin/micromamba, /work/py2b (Python 2.7.15, numpy 1.11.3, scipy 0.17.1,
# libgfortran 3, SimpleParse 2.2.4), /work/run/anc (the shipped FlowPy package, extracted
# from the arXiv e-print 1202.5984).
#
# Why these pins: scipy >= 0.19 rejects interp1d kind=4 ("Odd degree for now only"), and
# FlowPy's default interpolation_kind is 4. SimpleParse is not in the e-print; it is installed
# from PyPI at the pinned version.
set -euo pipefail
cd /work

if [ ! -x bin/micromamba ]; then
  mkdir -p bin
  curl -sSfL -o mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest
  tar -xjf mm.tar.bz2 -C . bin/micromamba
  rm -f mm.tar.bz2
fi

export MAMBA_ROOT_PREFIX=/work/mamba
if [ ! -x py2b/bin/python ]; then
  ./bin/micromamba create -y -p /work/py2b -c conda-forge \
    "python=2.7" "scipy=0.17.1" "numpy=1.11" "libgfortran=3"
fi

if [ ! -d py2b/lib/python2.7/site-packages/simpleparse ]; then
  ./py2b/bin/python -m pip install "SimpleParse==2.2.4"
fi

if [ ! -d run/anc ]; then
  mkdir -p run
  curl -sSfL -o run/ekprint.tar.gz http://arxiv.org/e-print/1202.5984
  tar -xzf run/ekprint.tar.gz -C run anc
fi

./py2b/bin/python -c "import simpleparse, scipy, numpy; print('ENV', scipy.__version__, numpy.__version__)"
