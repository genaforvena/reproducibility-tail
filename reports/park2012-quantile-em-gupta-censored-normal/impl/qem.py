# Reimplementation (basis: reimplemented) of the QEM iteration of Park (2012),
# arXiv:1203.4468v2, Sections 3.1 and 5.2, eqs. (25)-(26) with QEM quantiles.
# Written from the paper text; stdlib only.
#   q_{i,k} = quantile of the normal truncated to [a_i, b_i] at xi_k = (k-1/2)/K,
#   computed as mu + sigma * Phi^{-1}(Phi(Za) + xi_k (Phi(Zb) - Phi(Za))),
#   Zb = +inf (Phi = 1) for right-censored observations.
#   mu(s+1)    = (1/n) sum_i (1/K) sum_k q_{i,k}
#   sigma^2(s+1) = (1/n) sum_i (1/K) sum_k q_{i,k}^2 - mu(s+1)^2
# Data: Gupta's 10 observations, largest three right-censored at 1.778 (Table 5 text).
# Start mu(0)=0, sigma(0)=1, K=1000, 10 iterations.
import math
from statistics import NormalDist

N = NormalDist()
K = 1000
ITERS = 10
DATA = [(1.613, 1.613), (1.644, 1.644), (1.663, 1.663), (1.732, 1.732),
        (1.740, 1.740), (1.763, 1.763), (1.778, 1.778)] + [(1.778, math.inf)] * 3

def qem_step(mu, sig):
    total = 0.0
    total_sq = 0.0
    for a, b in DATA:
        if a == b:
            total += a * K
            total_sq += a * a * K
            continue
        pa = N.cdf((a - mu) / sig)
        pb = 1.0 if b == math.inf else N.cdf((b - mu) / sig)
        for k in range(1, K + 1):
            xi = (k - 0.5) / K
            z = mu + sig * N.inv_cdf(pa + xi * (pb - pa))
            total += z
            total_sq += z * z
    n = len(DATA)
    new_mu = total / (n * K)
    new_sig = math.sqrt(total_sq / (n * K) - new_mu * new_mu)
    return new_mu, new_sig

mu, sig = 0.0, 1.0
for _ in range(ITERS):
    mu, sig = qem_step(mu, sig)
print("VALUE QEM mu(10), Gupta censored normal, K=1000, 10 iterations %.4f" % mu)
print("VALUE QEM sigma(10), Gupta censored normal, K=1000, 10 iterations %.4f" % sig)
print("RAW mu=%.10f sigma=%.10f" % (mu, sig))
