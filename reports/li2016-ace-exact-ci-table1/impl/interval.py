#!/usr/bin/env python3
"""Section 3 exact interval for the registered Li-Ding observed table.

Implements the potential-table threshold search and outcome-label symmetry
described in Section 3, using integer assignment counts for exact p-values.
"""

from fractions import Fraction
from functools import lru_cache
from itertools import product
from math import comb


def compatible(n11, n10, n01, n00, N11, N10, N01):
    n = n11 + n10 + n01 + n00
    Np1 = N01 + N11
    return max(0, n11 - N10, N11 - n01, Np1 - n10 - n01) <= min(
        N11, n11, Np1 - n01, n - N10 - n01 - n10
    )


def accepted_lower(n11, n10, n01, n00, alpha=Fraction(1, 20)):
    """Return the lower endpoint for n*tau from Section 3's search."""
    n = n11 + n10 + n01 + n00
    m = n11 + n10
    if m > n // 2:
        raise ValueError("Section 3 first relabels treatment so m <= n/2")
    obs_hat = Fraction(n11, m) - Fraction(n01, n - m)
    total_assignments = comb(n, m)

    @lru_cache(maxsize=None)
    def p_two_sided(N11, N10, N01):
        N00 = n - N11 - N10 - N01
        if N00 < 0:
            return Fraction(0, 1)
        tau = Fraction(N10 - N01, n)
        observed_distance = abs(obs_hat - tau)
        tail = 0
        for x11 in range(N11 + 1):
            for x10 in range(N10 + 1):
                for x01 in range(N01 + 1):
                    x00 = m - x11 - x10 - x01
                    if not 0 <= x00 <= N00:
                        continue
                    treated_successes = x11 + x10
                    control_successes = (N11 - x11) + (N01 - x01)
                    estimate = Fraction(treated_successes, m) - Fraction(
                        control_successes, n - m
                    )
                    if abs(estimate - tau) >= observed_distance:
                        tail += (
                            comb(N11, x11)
                            * comb(N10, x10)
                            * comb(N01, x01)
                            * comb(N00, x00)
                        )
        return Fraction(tail, total_assignments)

    lower = None
    # Section 3 bounds the N11 search by the total observed successes.
    for N11 in range(n11 + n01 + 1):
        for N01 in range(n - N11 + 1):
            threshold = None
            for N10 in range(n - N11 - N01 + 1):
                tau = Fraction(N10 - N01, n)
                if tau <= obs_hat and p_two_sided(N11, N10, N01) >= alpha:
                    threshold = N10
                    break
            # If no accepted candidate is below the observed estimate, the
            # paper defines the threshold as the first N10 above it.
            if threshold is None:
                scaled_hat = obs_hat * n
                threshold = N01 + scaled_hat.numerator // scaled_hat.denominator + 1
            for N10 in range(threshold, n - N11 - N01 + 1):
                tau = Fraction(N10 - N01, n)
                if tau <= obs_hat and compatible(
                    n11, n10, n01, n00, N11, N10, N01
                ):
                    lower = tau if lower is None else min(lower, tau)
    if lower is None:
        raise RuntimeError("no compatible accepted potential table")
    return lower * n


def interval_n_tau(table, alpha=Fraction(1, 20)):
    n11, n10, n01, n00 = table
    lower = accepted_lower(n11, n10, n01, n00, alpha)
    # Relabel outcome y -> 1-y; this negates tau and exchanges the two limits.
    flipped = (n10, n11, n00, n01)
    upper = -accepted_lower(*flipped, alpha)
    return lower, upper


if __name__ == "__main__":
    lower, upper = interval_n_tau((1, 1, 1, 13))
    print(f"VALUE Lower endpoint for nτ {lower}")
    print(f"VALUE Upper endpoint for nτ {upper}")
