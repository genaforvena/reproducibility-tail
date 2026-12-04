#!/usr/bin/env python3
"""Independent labeled-assignment enumeration for the registered example."""

from fractions import Fraction
from itertools import combinations
from math import comb


def direct_interval(observed=(1, 1, 1, 13), alpha=Fraction(1, 20)):
    n11, n10, n01, n00 = observed
    n = sum(observed)
    m = n11 + n10
    obs_estimate = Fraction(n11, m) - Fraction(n01, n - m)
    obs = observed
    lo = hi = None

    for N11 in range(n + 1):
        for N10 in range(n - N11 + 1):
            for N01 in range(n - N11 - N10 + 1):
                N00 = n - N11 - N10 - N01
                types = ([ (1, 1) ] * N11 + [ (1, 0) ] * N10
                         + [ (0, 1) ] * N01 + [ (0, 0) ] * N00)
                tau = Fraction(N10 - N01, n)
                distance = abs(obs_estimate - tau)
                tail = compatible = 0
                for treated in combinations(range(n), m):
                    treated_set = set(treated)
                    a = b = c = d = 0
                    for j, (y1, y0) in enumerate(types):
                        if j in treated_set:
                            if y1:
                                a += 1
                            else:
                                b += 1
                        elif y0:
                            c += 1
                        else:
                            d += 1
                    if (a, b, c, d) == obs:
                        compatible += 1
                    estimate = Fraction(a, m) - Fraction(c, n - m)
                    if abs(estimate - tau) >= distance:
                        tail += 1
                if compatible and Fraction(tail, comb(n, m)) >= alpha:
                    lo = tau if lo is None else min(lo, tau)
                    hi = tau if hi is None else max(hi, tau)
    if lo is None:
        raise RuntimeError("no accepted compatible potential table")
    return lo * n, hi * n


if __name__ == "__main__":
    lower, upper = direct_interval()
    print(f"CROSSCHECK Lower endpoint for nτ {lower}")
    print(f"CROSSCHECK Upper endpoint for nτ {upper}")
