#!/usr/bin/env python3
"""Reimplement the Equation (1) absolute-error search in Soranzo & Epure (2012)."""
import math


def approximation(x: float) -> float:
    x2 = x * x
    exponent = (-1.2735457 * x2 - 0.1487936 * x2 * x2) / (
        1.0 + 0.1480931 * x2 + 0.0005160 * x2 * x2
    )
    return math.sqrt(-math.expm1(exponent))


def error(x: float) -> float:
    return abs(math.erf(x) - approximation(x))


def golden_max(left: float, right: float) -> tuple[float, float]:
    ratio = (math.sqrt(5.0) - 1.0) / 2.0
    x1, x2 = right - ratio * (right - left), left + ratio * (right - left)
    y1, y2 = error(x1), error(x2)
    for _ in range(120):
        if y1 < y2:
            left, x1, y1 = x1, x2, y2
            x2 = left + ratio * (right - left)
            y2 = error(x2)
        else:
            right, x2, y2 = x2, x1, y1
            x1 = right - ratio * (right - left)
            y1 = error(x1)
    x = (left + right) / 2.0
    return x, error(x)


def main() -> None:
    # Locate every sampled local peak on the proof's finite interval, then refine
    # each bracket. The paper separately bounds x > 4 by < 1e-5.
    intervals = 40000
    dx = 4.0 / intervals
    points = [error(i * dx) for i in range(intervals + 1)]
    peaks = []
    for i in range(1, intervals):
        if points[i] >= points[i - 1] and points[i] >= points[i + 1]:
            peaks.append(golden_max((i - 1) * dx, (i + 1) * dx))
    if not peaks:
        raise RuntimeError("no interior error maximum found on [0,4]")
    x, maximum = max(peaks, key=lambda pair: pair[1])
    print(f"interval=[0,4] samples={intervals + 1} refined_peaks={len(peaks)}")
    print(f"max_x={x:.15g}")
    print(f"max_abs_error_on_0_4={maximum:.17g}")
    print("paper_tail_bound_for_x_gt_4=1e-5")
    print(f"VALUE erf approximation maximum absolute error {maximum:.17g}")


if __name__ == "__main__":
    main()
