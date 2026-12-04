"""Numerically minimize the paper's Eq. 6 objective for Test 1."""
import math
left = [11., 58., 234., 102., 95.]
right = [30., 119., 439., 182., 230.]
coeff = [x*x/500. + y*y/1000. for x,y in zip(left,right)]
# KKT stationarity gives p_i=sqrt(c_i/lambda); solve sum(p_i)=1 by bisection.
lo, hi = 0., 1.
while math.fsum(math.sqrt(c/hi) for c in coeff) > 1.:
    hi *= 2.
for _ in range(200):
    mid = (lo + hi) / 2.
    if math.fsum(math.sqrt(c/mid) for c in coeff) > 1.:
        lo = mid
    else:
        hi = mid
p = [math.sqrt(c/hi) for c in coeff]
objective = math.fsum(c/pi for c,pi in zip(coeff,p)) - 1500.
print(f"VALUE Test 1 STAT {objective:.10f}")
