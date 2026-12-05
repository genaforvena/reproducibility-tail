#!/usr/bin/env bash
set -euo pipefail
tools/sandbox.sh dimitriadis2011-rectangle-scan-p15 -- bash -c 'g++ -std=c++17 -O2 -pipe -x c++ -o /work/rectangle-scan - && /work/rectangle-scan' < reports/dimitriadis2011-rectangle-scan-p15/impl/rectangle_scan.cpp
