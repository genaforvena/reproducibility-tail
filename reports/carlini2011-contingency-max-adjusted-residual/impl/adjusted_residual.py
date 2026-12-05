#!/usr/bin/env python3
"""Recompute Carlini and Rapallo (2011), Section 3, Example 1.

The paper prints the observed 4x4 table in Eq. (5) and gives the adjusted
residual formula immediately after it. For each cell, calculate Z_ij from
those row and column margins, then report max(abs(Z_ij)).
Source: https://arxiv.org/html/1102.0927v2
"""
from math import sqrt


def main() -> None:
    table = (
        (7, 2, 2, 2),
        (2, 2, 2, 2),
        (2, 2, 2, 2),
        (3, 2, 2, 2),
    )
    row_sums = [sum(row) for row in table]
    col_sums = [sum(table[i][j] for i in range(len(table))) for j in range(len(table[0]))]
    n = sum(row_sums)

    residuals = []
    for i, row in enumerate(table):
        for j, observed in enumerate(row):
            ri, cj = row_sums[i], col_sums[j]
            expected = ri * cj / n
            variance = ri * (n - ri) * cj * (n - cj) / n**3
            residuals.append((observed - expected) / sqrt(variance))

    print(f"VALUE Maximum absolute adjusted residual for Example 1 table {max(map(abs, residuals)):.10f}")


if __name__ == "__main__":
    main()
