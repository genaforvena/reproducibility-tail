#!/usr/bin/env bash
set -euo pipefail
id=lustig1989-netlib-afiro-optimal-objective
rtk tools/sandbox.sh --fetch "$id" -- bash -lc '
  set -euo pipefail
  mkdir -p /work/bin
  curl -fsSL https://micro.mamba.pm/api/micromamba/linux-64/2.10.0 -o /work/micromamba.tar.bz2
  echo "9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b  /work/micromamba.tar.bz2" | sha256sum -c
  tar -xj -C /work/bin bin/micromamba --strip-components=1 -f /work/micromamba.tar.bz2
  test "$(/work/bin/micromamba --version)" = "2.10.0"
  /work/bin/micromamba create -y -p /work/gf -c conda-forge gfortran_linux-64=13.2.0
  python3 -m pip install --no-deps --target /work/vendor numpy==2.2.3 highspy==1.10.0
  curl -fsSL https://netlib.org/lp/data/readme -o /work/readme
  echo "3e88f372892982e84ab41a65e005ecf1b4fbf19f3e8ada9fcb59a5ae87dd003c  /work/readme" | sha256sum -c
  curl -fsSL https://netlib.org/lp/data/afiro -o /work/afiro.mps
  echo "964d9df9579e2d16a025693b64057910ba99f1ec6bafe40ef0098319e40b28ba  /work/afiro.mps" | sha256sum -c
  curl -fsSL https://netlib.org/lp/data/emps.f -o /work/emps.f
  echo "cf167e9f957f5e39cc31851eb857d806678749f926a5869e2733fb52cf775038  /work/emps.f" | sha256sum -c
'
rtk proxy cat reports/lustig1989-netlib-afiro-optimal-objective/impl/solve.py | rtk tools/sandbox.sh "$id" -- sh -c 'cat > /work/solve.py'
rtk tools/sandbox.sh "$id" -- bash -lc '
  set -euo pipefail
  /work/gf/bin/x86_64-conda-linux-gnu-gfortran -ffixed-form -fallow-argument-mismatch /work/emps.f -o /work/emps
  /work/emps < /work/afiro.mps > /work/afiro-expanded.mps
  PYTHONPATH=/work/vendor python3 /work/solve.py /work/afiro-expanded.mps
'
