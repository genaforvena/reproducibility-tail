# Analytic self-check of the eq. (22) implementation on the same grid and map.
# For f(t)=t the normalised coefficient of P~_1 is sqrt(3/2) * int_{-1}^{1} t^2 dt = sqrt(3/2)*2/3 = 0.8164966.
# For f(t)=1 the normalised coefficient of P~_0 is (1/sqrt 2) * 2 = 1.4142136.
# For f(t)=t^2 the normalised coefficient of P~_2 is sqrt(5/2)*int t^2 P_2 dt = sqrt(5/2)*(4/15) = 0.4216370.
import math
def legendre(k, t):
    if k == 0: return 1.0
    p0, p1 = 1.0, t
    for n in range(1, k):
        p0, p1 = p1, ((2*n+1)*t*p1 - n*p0)/(n+1)
    return p1
def beta22(ys, ts, k, h):
    # eq. (22): (h/2)( y1 Pt(x1) + 2 sum_{i=2}^{n-1} y_i Pt(x_i) + y_n Pt(x_n) ), Pt = sqrt(k+1/2) P_k
    s = ys[0]*legendre(k, ts[0]) + ys[-1]*legendre(k, ts[-1]) + 2*sum(y*legendre(k, t) for y, t in zip(ys[1:-1], ts[1:-1]))
    return (h/2)*s*math.sqrt(k+0.5)
n = 629; N = n-1
xs = [-math.pi + 2*math.pi*i/N for i in range(n)]
ts = [x/math.pi for x in xs]; h = 2.0/N
print("f=t,  beta_1 (expect 0.8164966):", "%.7f" % beta22(ts, ts, 1, h))
print("f=1,  beta_0 (expect 1.4142136):", "%.7f" % beta22([1.0]*n, ts, 0, h))
print("f=t^2, beta_2 (expect 0.4216370):", "%.7f" % beta22([t*t for t in ts], ts, 2, h))
ys = [math.sin(3*x)*math.cos(5*x)*math.exp(-x) + 3*math.sin(math.pi*x)*math.exp(x/2) for x in xs]
print("paper-function P~_1 (eq 22) at t-grid: %.7f  (paper's column Pt_k, k=1: 12.44636)" % beta22(ys, ts, 1, h))
