#!/usr/bin/env python3
"""Closed-form reimplementation of Seshadri et al. (2015), Section 5.1."""

from math import erf, log, pi, sqrt


def objective(s: float) -> float:
    """Squared L2 distance in Eq. (26), integrated over the real line."""
    if s <= 0.0:
        raise ValueError("the standard deviation s must be positive")
    # q_s is N(3.5, s^2); t is uniform with density 1 on [3, 4].
    # Integral(t^2) = 1, integral(q_s^2) = 1/(2*sqrt(pi)*s),
    # and integral(t*q_s) = erf(1/(2*sqrt(2)*s)).
    return 1.0 + 1.0 / (2.0 * sqrt(pi) * s) - 2.0 * erf(1.0 / (2.0 * sqrt(2.0) * s))


def main() -> None:
    # The unique positive stationary point of Eq. (26), obtained by setting
    # its analytic derivative to zero. The derivative changes from negative
    # to positive there, so this is the global minimum for s > 0.
    s = sqrt(1.0 / (8.0 * log(2.0 * sqrt(2.0))))
    print(f"VALUE simple_response_optimal_s_10000 {s:.12f}")
    print(f"CHECK simple_response_minimum_distance {objective(s):.12f}")


if __name__ == "__main__":
    main()
