#!/usr/bin/env python3
"""Compute u(9) from Kong (2014), Eqs. (5), (8), (9), and §2.3."""
from fractions import Fraction
from itertools import combinations
from math import prod

p = [Fraction(1, 3), Fraction(1, 11), Fraction(100, 231), Fraction(1, 7)]
# Eq. (5): mu_i = p_i / (1 - p_i)
mu = [x / (1 - x) for x in p]
# Eq. (8): S_k are elementary symmetric functions of the mu_i.
S = {k: sum((prod(c) for c in combinations(mu, k)), Fraction(0))
     for k in range(1, 5)}
N = 9
# At x=1, Eq. (9) is P(y)/D(y), with the coefficients below.
P = [Fraction(0), S[1], 2*S[2], 3*S[3], 4*S[4]]
# D=1-Q, where Q=S2*y^2 + 2*S3*y^3 + 3*S4*y^4.
Q = [Fraction(0), Fraction(0), S[2], 2*S[3], 3*S[4]]
# Coefficient recurrence from D*u=P.
u = [Fraction(0) for _ in range(N + 1)]
for n in range(1, N + 1):
    u[n] = (P[n] if n < len(P) else 0)
    u[n] += S[2]*(u[n-2] if n >= 2 else 0)
    u[n] += 2*S[3]*(u[n-3] if n >= 3 else 0)
    u[n] += 3*S[4]*(u[n-4] if n >= 4 else 0)

# Independent coefficient check using P*(1+Q+Q^2+...) truncated at degree 9.
def multiply(a, b):
    out = [Fraction(0) for _ in range(min(N + 1, len(a) + len(b) - 1))]
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            if i + j <= N:
                out[i + j] += x * y
    return out
series = [Fraction(1)]
power = [Fraction(1)]
for _ in range(4):
    power = multiply(power, Q)
    series = [
        (series[i] if i < len(series) else 0) + (power[i] if i < len(power) else 0)
        for i in range(N + 1)
    ]
check = multiply(P, series)[N]
assert check == u[N]
print(f"VALUE FRLM normalization coefficient u(9) {float(u[N]):.12f}")
