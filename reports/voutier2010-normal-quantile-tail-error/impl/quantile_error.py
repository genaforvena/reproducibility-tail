#!/usr/bin/env python3
"""Reimplement Voutier (2010), Section 2.2.1, and maximize its tail error."""
import math
from statistics import NormalDist

C0 = 16.896201479841517652
C1 = -2.793522347562718412
C2 = -8.731478129786263127
C3 = -1.000182518730158122
CP0 = 16.682320830719986527
CP1 = 4.120411523939115059
D0 = 7.173787663925508066
D1 = 8.759693508958633869
P_MAX = 0.0465
R_MIN = math.sqrt(math.log(1.0 / (P_MAX * P_MAX)))
R_MAX = 37.0


def approximation(r):
    return (C3 * r**3 + C2 * r**2 + C1 * r + C0) / (r**2 + D1 * r + D0)


def normal_quantile_lower(p):
    """Invert Phi(-x)=p by bisection on erfc(x/sqrt(2))/2."""
    target = 2.0 * p
    lo, hi = 0.0, 50.0
    for _ in range(100):
        mid = (lo + hi) / 2.0
        if math.erfc(mid / math.sqrt(2.0)) > target:
            lo = mid
        else:
            hi = mid
    return -(lo + hi) / 2.0


def absolute_error(r):
    p = math.exp(-0.5 * r * r)
    return abs(approximation(r) - normal_quantile_lower(p))


def golden_max(left, right, iterations=90):
    ratio = (math.sqrt(5.0) - 1.0) / 2.0
    x1 = right - ratio * (right - left)
    x2 = left + ratio * (right - left)
    y1, y2 = absolute_error(x1), absolute_error(x2)
    for _ in range(iterations):
        if y1 < y2:
            left, x1, y1 = x1, x2, y2
            x2 = left + ratio * (right - left)
            y2 = absolute_error(x2)
        else:
            right, x2, y2 = x2, x1, y1
            x1 = right - ratio * (right - left)
            y1 = absolute_error(x1)
    r = (left + right) / 2.0
    return absolute_error(r), r


def main():
    # Dense bracketing locates every visible local maximum before refinement.
    count = 20000
    rs = [R_MIN + (R_MAX - R_MIN) * i / count for i in range(count + 1)]
    errors = [absolute_error(r) for r in rs]
    candidates = [(errors[0], rs[0]), (errors[-1], rs[-1])]
    for i in range(1, count):
        if errors[i] >= errors[i - 1] and errors[i] >= errors[i + 1]:
            candidates.append(golden_max(rs[i - 1], rs[i + 1]))
    maximum, r_at_max = max(candidates)
    p_at_max = math.exp(-0.5 * r_at_max * r_at_max)
    print(f"interval_r {R_MIN:.17g} {R_MAX:.17g}")
    print(f"maximum_at_r {r_at_max:.17g}")
    if r_at_max == R_MIN:
        independent = abs(approximation(R_MIN) - NormalDist().inv_cdf(P_MAX))
        print(f"endpoint_error_independent_inverse {independent:.17g}")
    print(f"maximum_at_p {p_at_max:.17g}")
    print(f"maximum_absolute_error {maximum:.17g}")
    print(f"VALUE Lower-tail maximum absolute quantile error {maximum:.17g}")


if __name__ == "__main__":
    main()
