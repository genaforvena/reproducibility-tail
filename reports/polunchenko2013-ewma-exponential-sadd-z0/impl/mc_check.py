# CC0. Independent Monte Carlo cross-check of the EWMA ARL and ADD_0 (= SADD at z = 0) at the
# design the paper prints for gamma = 10^2: lambda = 0.285, threshold A = 2.1065779 (chosen so that
# the ARL series (3.7)-(3.8) gives ARL = 100; the paper's own reading is lambda = 0.275, A = 2.07).
# Model: V_0 = 0, V_{n+1} = (1-lam) V_n + lam X_n, stop at the first n >= 1 with V_n >= A.
# X ~ Exp(mean 1) under P_inf; Exp(mean 1+theta), theta = 0.5, under P_0.
# Two passes with different seeds (second pass is the confirmation the charter asks for).
import random
lam, A, theta = 0.285, 2.1065779, 0.5
alpha = 1.0 - lam

def run(mean, n, seed):
    rng = random.Random(seed)
    tot = tot2 = 0.0
    for _ in range(n):
        v, t = 0.0, 0
        while True:
            t += 1
            v = alpha * v + lam * rng.expovariate(1.0 / mean)
            if v >= A:
                break
        tot += t
        tot2 += t * t
    m = tot / n
    return m, ((tot2 / n - m * m) / n) ** 0.5

for p, (sa, sd) in enumerate([(20130713, 20130714), (70710001, 70710002)], start=1):
    arl, arl_se = run(1.0, 200000, sa)
    add, add_se = run(1.0 + theta, 400000, sd)
    print("pass %d: MC ARL = %.3f (se %.3f)   MC ADD_0 (SADD at z=0, P_0) = %.3f (se %.3f)" % (p, arl, arl_se, add, add_se), flush=True)
