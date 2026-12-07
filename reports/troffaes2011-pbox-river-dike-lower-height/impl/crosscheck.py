#!/usr/bin/env python3
"""Independent derivative-form evaluation of the Section 8.2 integral."""

import math

from calc import BETA, LENGTH, MU, WIDTH, lower_f, overflow


def o_derivative(z: float) -> float:
    r = (1.0 + z) / 2.0
    q = MU - BETA * math.log(-math.log(r))
    if q <= 0.0:
        return 0.0
    q_prime = BETA / (2.0 * r * (-math.log(r)))
    denom = (30.0 - 15.0 * z) * math.sqrt((5.0 - 2.0 * z) / LENGTH) * WIDTH
    value = (q / denom) ** (3.0 / 5.0)
    log_derivative = q_prime / q + 15.0 / (30.0 - 15.0 * z) + 1.0 / (5.0 - 2.0 * z)
    return value * (3.0 / 5.0) * log_derivative


def direct_integral(intervals: int = 32768) -> float:
    # The paper's integral after t=o(-x) is integral_0^1 F(x)o'(-x)dx.
    # Use x=x_cut*(1-s^3) so the integrable endpoint singularity at q=0 is
    # regularized before applying composite Simpson in s.
    lo, hi = 0.0, 1.0
    for _ in range(80):
        mid = (lo + hi) / 2.0
        if overflow(-mid) > 0.0:
            lo = mid
        else:
            hi = mid
    x_cut = (lo + hi) / 2.0
    n = intervals if intervals % 2 == 0 else intervals + 1
    h = 1.0 / n
    total = 0.0
    for i in range(n + 1):
        s = i * h
        x = x_cut * (1.0 - s**3)
        dx_ds = 3.0 * x_cut * s**2
        y = lower_f(x) * o_derivative(-x) * dx_ds
        weight = 1 if i in (0, n) else (4 if i % 2 else 2)
        total += weight * y
    return total * h / 3.0


if __name__ == "__main__":
    print(f"CROSSCHECK {direct_integral():.12f}")
