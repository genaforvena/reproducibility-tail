"""Power series for the Bingham normalising constant, from Sei & Kume (arXiv:1304.7973v1), eq. (21)
with all multiplicities d_i = 1 (theta has distinct entries in Table 1: theta_i = (p-i)/(2p)).

C(theta)/C(0) = sum_k [prod_i theta_i^{k_i} / k_i!] * [prod_i Gamma(k_i+1/2)/Gamma(1/2)]
                 * Gamma(p/2) / Gamma(sum_i k_i + p/2)

with C(0) = 2 pi^{p/2} / Gamma(p/2) (the paper's normalisation). The first component of
G~(theta) is C(theta) itself (Corollary 2), so G~_1(theta)/C(0) = C(theta)/C(0).

Summed over total degree n = |k| = 0..NMAX; stops when a whole degree contributes < 1e-15.
Pure Python (math.lgamma), no third-party packages.
"""
import math
import itertools
import sys


def compositions(n, parts):
    """All tuples of `parts` non-negative integers summing to n."""
    if parts == 1:
        yield (n,)
        return
    for first in range(n + 1):
        for rest in compositions(n - first, parts - 1):
            yield (first,) + rest


def ratio_over_C0(theta, nmax=80, tol=1e-15):
    p = len(theta)
    log_half_pow = math.lgamma(p / 2.0)
    total = 0.0
    last_degree_terms = []
    for n in range(nmax + 1):
        deg_sum = 0.0
        for k in compositions(n, p):
            # prod theta^k / k!  (0**0 == 1 in Python)
            log_t = 0.0
            zero = False
            for th, ki in zip(theta, k):
                if ki == 0:
                    continue
                if th == 0.0:
                    zero = True
                    break
                log_t += ki * math.log(th) - math.lgamma(ki + 1)
            if zero:
                continue
            # prod Gamma(k_i + 1/2) / Gamma(1/2)^p, and Gamma(p/2) / Gamma(n + p/2)
            log_g = sum(math.lgamma(ki + 0.5) - math.lgamma(0.5) for ki in k)
            log_g += log_half_pow - math.lgamma(n + p / 2.0)
            deg_sum += math.exp(log_t + log_g)
        total += deg_sum
        if n > 2 and abs(deg_sum) < tol:
            return total, n
    raise RuntimeError("series did not converge by degree %d" % nmax)


if __name__ == "__main__":
    # Table 1 row p=5: theta_i = (p-i)/(2p), i = 1..p
    p = 5
    theta = [(p - i) / (2.0 * p) for i in range(1, p + 1)]
    # Cross-check: p=2 row of Table 1 gives 1.137579 for the first component (theta = (1/4, 0)).
    v2, n2 = ratio_over_C0([(2 - i) / 4.0 for i in range(1, 3)])
    print("CHECK p=2 first component %.9f (paper 1.137579), degree %d" % (v2, n2))
    v, n = ratio_over_C0(theta)
    print("theta", theta)
    print("degree_stop", n)
    print("VALUE p5_first_component %.12f" % v)
