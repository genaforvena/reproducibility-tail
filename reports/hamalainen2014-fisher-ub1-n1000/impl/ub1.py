#!/usr/bin/env python3
"""Reimplement Hämäläinen (2014), Section 2's probability form of ub1.

The paper defines ub1 = p0 * P(XA)P(not-X not-A)/delta(X,A), where p0 is
the first term of the one-sided Fisher tail and delta is the leverage.  The
registered 2x2 table has margins 500 and 500, with m(XA)=269.
"""
import math


def log_choose(n, k):
    return math.lgamma(n + 1) - math.lgamma(k + 1) - math.lgamma(n - k + 1)


def run():
    n, mx, ma, mxa = 1000, 500, 500, 269
    mx_not_a = mx - mxa
    mnotx_a = ma - mxa
    mnotx_nota = n - mx - ma + mxa

    # Section 1 Fisher probability, p0 = P(M(XA)=269 | fixed margins).
    p0 = math.exp(log_choose(mx, mxa) + log_choose(n - mx, ma - mxa)
                  - log_choose(n, ma))

    # Section 2's stated equivalent probability expression for ub1.
    p_xa = mxa / n
    p_notx_nota = mnotx_nota / n
    p_x_not_a = mx_not_a / n
    p_notx_a = mnotx_a / n
    delta = p_xa - (mx / n) * (ma / n)
    ub1 = p0 * p_xa * p_notx_nota / delta
    ub1_equivalent = p0 * (1.0 + p_x_not_a * p_notx_a / delta)
    if not math.isclose(ub1, ub1_equivalent, rel_tol=1e-13, abs_tol=0.0):
        raise ArithmeticError("paper's two ub1 expressions disagree")

    # Independent check from the exact Fisher tail formula in Section 1:
    # sum p_i, using the paper's adjacent-term ratio q_i.
    term = p0
    fisher_tail = term
    j_max = min(mx_not_a, mnotx_a)
    for i in range(1, j_max + 1):
        term *= ((mx_not_a - i + 1) * (mnotx_a - i + 1)
                 / ((mxa + i) * (mnotx_nota + i)))
        fisher_tail += term
    if ub1 + 1e-15 < fisher_tail:
        raise ArithmeticError("ub1 fell below the exact Fisher tail")

    return p0, fisher_tail, ub1


if __name__ == "__main__":
    p0, exact, ub1 = run()
    print(f"p0={p0:.15g} exact_fisher_tail={exact:.15g} ub1={ub1:.15g}")
    print(f"VALUE ub1_n1000_mxa269 {ub1:.15g}")
