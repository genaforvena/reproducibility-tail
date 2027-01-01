# Reading sensitivity for eq. (23) (the reimplementation's formula for f is garbled in the arXiv text).
# Same grid, map and trapezoid estimator as trapezoid.py; only the test function changes.
import math

def legendre(k, t):
    if k == 0: return 1.0
    p0, p1 = 1.0, t
    for n in range(1, k):
        p0, p1 = p1, ((2*n+1)*t*p1 - n*p0)/(n+1)
    return p1

def trap(vals, h):
    return h*(0.5*(vals[0] + vals[-1]) + sum(vals[1:-1]))

n = 629; N = n - 1
xs = [-math.pi + 2*math.pi*i/N for i in range(n)]
ts = [x/math.pi for x in xs]
ht = 2.0/N
readings = {
 "as_printed_e^-x_and_e^x/2": lambda x: math.sin(3*x)*math.cos(5*x)*math.exp(-x) + 3*math.sin(math.pi*x)*math.exp(x/2),
 "exponents_swapped": lambda x: math.sin(3*x)*math.cos(5*x)*math.exp(x/2) + 3*math.sin(math.pi*x)*math.exp(-x),
 "no_exp_on_first_term": lambda x: math.sin(3*x)*math.cos(5*x) + 3*math.sin(math.pi*x)*math.exp(x/2),
}
for name, g in readings.items():
    ys = [g(x) for x in xs]
    for k in (0, 1, 2, 3):
        c = trap([y*legendre(k, t) for y, t in zip(ys, ts)], ht)
        print(name, "k=%d" % k, "unnorm %.7f" % c, "norm %.7f" % (c*math.sqrt(k+0.5)))
