#!/usr/bin/env python3
"""Importance sampling from Gertsbakh et al. (2013), Section 2, Algorithm 2.1.

The queue fixes seed 1. The paper does not name a PRNG, so this reproduction
uses Python's standard-library random.Random (MT19937) stream, without tuning.
"""
import math
import random

N_VARS = 10
RATE = 0.03
DRAWS_PER_ESTIMATE = 100 * N_VARS
REPEATS = 10
SEED = 1

rng = random.Random(SEED)
estimates = []
for _ in range(REPEATS):
    total = 0.0
    for _ in range(DRAWS_PER_ESTIMATE):
        ys = [rng.expovariate(N_VARS) for _ in range(N_VARS)]
        ysum = sum(ys)
        if ysum <= 1.0:
            # Product density ratio, evaluated in log space for stability.
            log_weight = N_VARS * math.log(RATE / N_VARS) + (N_VARS - RATE) * ysum
            total += math.exp(log_weight)
    estimates.append(total / DRAWS_PER_ESTIMATE)
    print(f"RUN {len(estimates)} {estimates[-1]:.17g}")
mean = sum(estimates) / REPEATS
print(f"VALUE Model 1 IS estimated probability {mean:.17g}")
