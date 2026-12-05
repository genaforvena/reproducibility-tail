#!/usr/bin/env python3
"""Calculate the median of the 171 cells printed in Dong et al. Figure 18."""
import csv
import statistics
import sys

with open(sys.argv[1], newline="", encoding="utf-8") as source:
    values = [float(cell) for row in csv.reader(source) for cell in row]
if len(values) != 171:
    raise SystemExit(f"expected 171 printed cells, found {len(values)}")
print(f"VALUE israel_paid_claim_median {statistics.median(values):g}")
