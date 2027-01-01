# Reimplementation, written from the paper's text (Pillai, Stuart, Thiery 2012, Section 3.3 and the
# Theorem 3.2 discussion). No author code exists in the arXiv source (paper TeX + one EPS figure only).
#
# Model: MALA speed function h(l) = l * alpha(l), with alpha(l) = E[min(1, exp(Z_l))] and
# Z_l ~ Normal(mean = -l^3/4, variance = l^3/2), as stated in the queue entry's claim.
#
# Two independent routes to alpha(l):
#   (a) direct numerical quadrature of E[min(1, exp(Z))] under the stated normal law;
#   (b) the closed form 2*Phi(-sigma/2) with sigma = sqrt(l^3/2), which holds for a normal with
#       mean -sigma^2/2 (and is the form that the quadrature in (a) must agree with).
# The optimum is found by a dense grid followed by golden-section refinement on h.
#
# Usage: python3 -I mala_accept.py GRID_POINTS QUAD_POINTS
import math
import sys

GRID = int(sys.argv[1]) if len(sys.argv) > 1 else 20000
QUAD = int(sys.argv[2]) if len(sys.argv) > 2 else 200000


def Phi(x):
    return 0.5 * math.erfc(-x / math.sqrt(2.0))


def alpha_quad(ell, n=QUAD):
    """E[min(1, e^Z)], Z ~ N(mu, s^2), mu = -ell^3/4, s^2 = ell^3/2, by composite Simpson."""
    mu = -ell ** 3 / 4.0
    s = math.sqrt(ell ** 3 / 2.0)
    lo, hi = mu - 14.0 * s, mu + 14.0 * s
    if n % 2:
        n += 1
    h = (hi - lo) / n
    total = 0.0
    for i in range(n + 1):
        z = lo + i * h
        dens = math.exp(-0.5 * ((z - mu) / s) ** 2) / (s * math.sqrt(2.0 * math.pi))
        f = min(1.0, math.exp(z)) * dens
        w = 1 if i in (0, n) else (4 if i % 2 else 2)
        total += w * f
    return total * h / 3.0


def alpha_closed(ell):
    return 2.0 * Phi(-math.sqrt(ell ** 3 / 2.0) / 2.0)


def h(ell, alpha=alpha_closed):
    return ell * alpha(ell)


def argmax_h(alpha, grid=GRID, lo=0.05, hi=6.0):
    best_x, best_v = lo, -1.0
    for i in range(grid + 1):
        x = lo + (hi - lo) * i / grid
        v = h(x, alpha)
        if v > best_v:
            best_x, best_v = x, v
    a, b = max(lo, best_x - (hi - lo) / grid), min(hi, best_x + (hi - lo) / grid)
    gr = (math.sqrt(5.0) - 1.0) / 2.0
    c, d = b - gr * (b - a), a + gr * (b - a)
    for _ in range(60):
        if h(c, alpha) > h(d, alpha):
            b = d
        else:
            a = c
        c, d = b - gr * (b - a), a + gr * (b - a)
    x = 0.5 * (a + b)
    return x, h(x, alpha)


if __name__ == "__main__":
    # Cross-check the two routes of alpha at a few points before trusting the optimum.
    for ell in (0.5, 1.0, 1.5, 2.0):
        q, c = alpha_quad(ell), alpha_closed(ell)
        print("CHECK alpha ell=%.2f quad=%.10f closed=%.10f diff=%.2e" % (ell, q, c, abs(q - c)))
    x_c, hv_c = argmax_h(alpha_closed)
    x_q, hv_q = argmax_h(alpha_quad, grid=200)
    print("CHECK argmax closed-form ell*=%.8f alpha=%.10f" % (x_c, alpha_closed(x_c)))
    print("CHECK argmax quadrature  ell*=%.8f alpha=%.10f" % (x_q, alpha_quad(x_q)))
    print("VALUE optimal_mala_acceptance_probability %.10f" % alpha_closed(x_c))
