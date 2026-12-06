#!/usr/bin/env python3
"""Solve the registered AFIRO MPS instance with pinned HiGHS.

Reimplementation basis: the registered claim is the minimum objective of the
AFIRO instance. The MPS file carries the complete linear program; this script
loads and solves that model without changing its objective, rows, columns or
bounds. The expected comparison value is the AFIRO entry in Netlib's
PROBLEM SUMMARY TABLE, reported as MINOS 5.3's objective.
"""
import sys
import highspy

model_path = sys.argv[1]
h = highspy.Highs()
h.setOptionValue("output_flag", False)
if h.readModel(model_path) != highspy.HighsStatus.kOk:
    raise SystemExit("HiGHS could not read the AFIRO MPS model")
if h.run() != highspy.HighsStatus.kOk:
    raise SystemExit("HiGHS failed while solving the AFIRO MPS model")
if h.getModelStatus() != highspy.HighsModelStatus.kOptimal:
    raise SystemExit(f"AFIRO model status was {h.modelStatusToString(h.getModelStatus())}")
print(f"VALUE AFIRO minimum objective value {h.getObjectiveValue():.12g}")
