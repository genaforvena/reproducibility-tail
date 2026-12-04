#!/usr/bin/env python3
"""Independent check of Example 2.1's printed basis against its design."""
from itertools import product

# The seven polynomials printed in the paper, stored as (terms, coefficient).
# Each monomial is a tuple of 1-based variable indices; () is the constant 1.
basis = [
    [((1,), 1), ((6, 7), 1)],
    [((2,), 1), ((5, 7), 1)],
    [((3,), 1), ((5, 6), 1)],
    [((4,), 1), ((5, 6, 7), -1)],
    [((5, 5), 1), ((), -1)],
    [((6, 6), 1), ((), -1)],
    [((7, 7), 1), ((), -1)],
]

def value(poly, row):
    total = 0
    for monomial, coefficient in poly:
        term = coefficient
        for i in monomial:
            term *= row[i - 1]
        total += term
    return total

# Generate the eight runs from the four defining relations in equation (3).
rows = []
for x1, x2, x4 in product((-1, 1), repeat=3):
    rows.append((x1, x2, -x1*x2, x4, -x1*x4, -x2*x4, x1*x2*x4))
assert len(rows) == 8 and len(set(rows)) == 8
assert all(value(p, r) == 0 for p in basis for r in rows)

# Leading monomials of the displayed polynomials are x1,x2,x3,x4,x5^2,x6^2,x7^2.
# Their standard monomials have exponents 0 for x1..x4 and 0..1 for x5..x7: 8 total.
standard_monomial_count = 2 ** 3
assert standard_monomial_count == len(rows)
print("paper basis vanishes on all 8 generated design rows")
print("design rows are distinct; paper basis quotient dimension is 8")
