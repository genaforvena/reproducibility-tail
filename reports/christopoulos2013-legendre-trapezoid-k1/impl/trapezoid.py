# Reimplementation (rerun, 2027-01-01) of the trapezoidal Legendre-coefficient estimate
# of Christopoulos (arXiv:1311.7525v1), eq. (22), applied to the Section 3 test function
# eq. (23) on n = 629 equispaced points x_i, i = 0..628, on [-pi, pi], mapped to [-1, 1]
# by eq. (16): t = (2x - a - b)/(b - a) = x/pi. Prints several readings of the estimator
# so that the registered claim (beta_1 = 12.33649, column P_k of Table 1) can be checked
# against each reading. The registered claim and tolerance are not edited.
import math

def f(x):
    return math.sin(3*x)*math.cos(5*x)*math.exp(-x) + 3*math.sin(math.pi*x)*math.exp(x/2)

def legendre(k, t):
    # unnormalised P_k by three-term recurrence
    if k == 0: return 1.0
    p0, p1 = 1.0, t
    for n in range(1, k):
        p0, p1 = p1, ((2*n+1)*t*p1 - n*p0)/(n+1)
    return p1

n = 629
N = n - 1
xs = [-math.pi + 2*math.pi*i/N for i in range(n)]
ys = [f(x) for x in xs]
ts = [x/math.pi for x in xs]          # eq. (16) map to [-1,1]
ht = 2.0/N                             # spacing in t
hx = 2*math.pi/N                       # spacing in x (raw, no map)

def trap(vals, h):
    s = 0.5*(vals[0] + vals[-1]) + sum(vals[1:-1])
    return h*s

def variant_trap_t(k, normalised):
    g = [y*legendre(k, t) for y, t in zip(ys, ts)]
    c = trap(g, ht)
    return c*(math.sqrt(k+0.5) if normalised else 1.0)

def variant_trap_x(k, normalised):
    g = [y*legendre(k, t) for y, t in zip(ys, ts)]   # Legendre basis evaluated at t
    c = trap(g, hx)                                   # but integrated in raw x
    return c*(math.sqrt(k+0.5) if normalised else 1.0)

def variant_discrete_ls(k):
    # eq. (20) style: sum y_i P_k(t_i) / sum P_k(t_i)^2
    num = sum(y*legendre(k, t) for y, t in zip(ys, ts))
    den = sum(legendre(k, t)**2 for t in ts)
    return num/den

table = {0: -0.0001255282, 1: 12.33649, 2: 1.852769, 3: -54.36178}
print("n =", n, " h_t =", ht, " h_x =", hx)
print("k | table P_k | trap[-1,1] unnorm | trap[-1,1] norm*sqrt(k+1/2) | trap raw-x unnorm | trap raw-x norm | discrete LS")
for k in range(0, 4):
    print(k, table[k],
          "%.7f" % variant_trap_t(k, False),
          "%.7f" % variant_trap_t(k, True),
          "%.7f" % variant_trap_x(k, False),
          "%.7f" % variant_trap_x(k, True),
          "%.7f" % variant_discrete_ls(k))
print("VALUE beta_1_trap_unnorm_t %.8f" % variant_trap_t(1, False))
print("VALUE beta_1_trap_norm_t %.8f" % variant_trap_t(1, True))
print("VALUE beta_1_trap_unnorm_x %.8f" % variant_trap_x(1, False))
print("VALUE beta_1_trap_norm_x %.8f" % variant_trap_x(1, True))
print("VALUE beta_1_discrete_ls %.8f" % variant_discrete_ls(1))
