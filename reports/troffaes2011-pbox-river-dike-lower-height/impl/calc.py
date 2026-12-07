#!/usr/bin/env python3
"""Reimplement the Section 8.2 lower-expectation integral from the paper."""

import math


MU = 1335.0
BETA = 716.0
WIDTH = 300.0
LENGTH = 6400.0


def overflow(z: float) -> float:
    """Paper's o(z), Eq. (18) and the displayed expression following Eq. (19).

    The river-dike text gives mu=1335, beta=716, b=300, ell=6400, and
    o(z) = [q(z) / ((30-15z)*sqrt((5-2z)/ell)*b)]^(3/5), with
    q(z)=mu-beta*ln(-ln((1+z)/2)); negative q maps to zero overflow.
    """
    r = (1.0 + z) / 2.0
    if r <= 0.0:
        return 0.0
    q = MU - BETA * math.log(-math.log(r))
    if q <= 0.0:
        return 0.0
    denom = (30.0 - 15.0 * z) * math.sqrt((5.0 - 2.0 * z) / LENGTH) * WIDTH
    return (q / denom) ** (3.0 / 5.0)


def lower_f(z: float) -> float:
    """Unknown-dependence Frechet lower bound from Section 8.2."""
    return max(0.0, -3.0 + z + 3.0 * (1.0 - (1.0 - z) ** 2))


def inverse_negative_o(t: float, x_cut: float, o0: float) -> float:
    """Solve o(-x)=t on x in [0,x_cut], returning x."""
    if t <= 0.0:
        return x_cut
    if t >= o0:
        return 0.0
    lo, hi = 0.0, x_cut
    # o(-x) decreases continuously from o(0) to 0 over this interval.
    for _ in range(64):
        mid = (lo + hi) / 2.0
        if overflow(-mid) > t:
            lo = mid
        else:
            hi = mid
    return (lo + hi) / 2.0


def lower_expectation(intervals: int = 4096) -> float:
    """Evaluate integral_0^o(0) F(-o^-1(t)) dt by composite Simpson rule."""
    if intervals % 2:
        raise ValueError("Simpson interval count must be even")
    lo, hi = 0.0, 1.0
    # Find the point where q(-x) crosses zero; beyond it o(-x)=0.
    for _ in range(80):
        mid = (lo + hi) / 2.0
        if overflow(-mid) > 0.0:
            lo = mid
        else:
            hi = mid
    x_cut = (lo + hi) / 2.0
    o0 = overflow(0.0)
    step = o0 / intervals
    total = 0.0
    for i in range(intervals + 1):
        t = i * step
        x = inverse_negative_o(t, x_cut, o0)
        weight = 1 if i in (0, intervals) else (4 if i % 2 else 2)
        total += weight * lower_f(x)
    return total * step / 3.0


if __name__ == "__main__":
    print(f"VALUE river_dike_lower_expected_overflow_height_m {lower_expectation():.12f}")
