#!/usr/bin/env python3
"""Monte Carlo estimate of Gaussian SR STADD for the registered Table 2 cell.

Model: f=N(0,1), anticipated post-change N(0.1,1), actual N(1,1).
SR recursion R_n=(1+R_{n-1}) exp(0.1 X_n - 0.005), reset R to zero at alarm.
The threshold is the paper's Table 1 threshold for anticipated mean 0.1 and
ARL target 100: A=94.34. Sample the stationary pre-change SR state, then
simulate delay under the actual post-change distribution. The pre-change
chain is sampled every 200 steps; this is a Monte Carlo implementation, not
the authors' integral-equation method.
"""
import random

N = 250_000
A = 94.34
THETA_TILDE = 0.1
THETA_TRUE = 1.0
SEED = 20150418
rng = random.Random(SEED)
r = 0.0
# Burn in the pre-change renewal process.
for _ in range(10_000):
    r = (1.0 + r) * rng.lognormvariate(-THETA_TILDE**2 / 2, THETA_TILDE)
    if r >= A:
        r = 0.0

delays = 0
delays_sq = 0
prechange_crossings = 0
for _ in range(N):
    # Sample the pre-change SR state at a fixed interval from its stationary chain.
    for _ in range(200):
        r = (1.0 + r) * rng.lognormvariate(-THETA_TILDE**2 / 2, THETA_TILDE)
        if r >= A:
            r = 0.0
            prechange_crossings += 1
    start = r
    post_r = start
    delay = 0
    while True:
        # Under N(theta_true,1), log LR has mean theta_tilde*theta_true - theta_tilde^2/2
        # and standard deviation theta_tilde.
        log_lr = rng.gauss(THETA_TILDE * THETA_TRUE - THETA_TILDE**2 / 2, THETA_TILDE)
        post_r = (1.0 + post_r) * __import__('math').exp(log_lr)
        delay += 1
        if post_r >= A:
            break
    delays += delay
    delays_sq += delay * delay
mean = delays / N
variance = (delays_sq / N) - mean * mean
se = (variance / N) ** 0.5
print(f"METHOD Monte Carlo; seed={SEED}; samples={N}; prechange_interval=200; burnin=10000")
print(f"ESTIMATE {mean:.8f} SE {se:.8f}; rough_95pct={mean-1.96*se:.8f}..{mean+1.96*se:.8f}; prechange_crossings={prechange_crossings}")
print(f"VALUE STADD at theta_tilde 0.1, theta 1.0, ARL 100 {mean:.8f}")
