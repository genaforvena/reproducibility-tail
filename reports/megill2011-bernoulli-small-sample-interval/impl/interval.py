#!/usr/bin/env python3
"""Invert the integer-shape regularized beta CDF for the registered example.

Method source: Megill & Pavicic (2011), Section 2, Eqs. (conf1) and (conf2),
Example 1. Its parameters are c=0.8, m=0, n=5; the paper specifies the
quantile probabilities 0.1 and 0.9 and beta shapes (m+1,n-m+1)=(1,6).
"""

from math import comb


def regularized_beta_integer(x: float, a: int, b: int) -> float:
    """I_x(a,b), evaluated as the binomial tail for positive integers a,b."""
    n = a + b - 1
    return sum(comb(n, j) * x**j * (1.0 - x) ** (n - j)
               for j in range(a, n + 1))


def beta_quantile_integer(probability: float, a: int, b: int) -> float:
    lo, hi = 0.0, 1.0
    for _ in range(100):
        mid = (lo + hi) / 2.0
        if regularized_beta_integer(mid, a, b) < probability:
            lo = mid
        else:
            hi = mid
    return (lo + hi) / 2.0


def main() -> None:
    # Uniform prior and m=0 successes in n=5 trials give Beta(m+1,n-m+1)=Beta(1,6).
    lower = beta_quantile_integer(0.1, 1, 6)
    upper = beta_quantile_integer(0.9, 1, 6)
    # Independent algebraic cross-check: I_x(1,6)=1-(1-x)^6.
    lower_check = 1.0 - 0.9 ** (1.0 / 6.0)
    upper_check = 1.0 - 0.1 ** (1.0 / 6.0)
    assert abs(lower - lower_check) < 1e-14
    assert abs(upper - upper_check) < 1e-14
    print(f"VALUE Lower endpoint x1 {lower:.15g}")
    print(f"VALUE Upper endpoint x2 {upper:.15g}")
    print(f"CROSSCHECK lower {lower_check:.15g}")
    print(f"CROSSCHECK upper {upper_check:.15g}")


if __name__ == "__main__":
    main()
