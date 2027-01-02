# CC0. Reimplementation of the EWMA ARL and SADD integral equations of
# Polunchenko, Sokolov, Tartakovsky (arXiv:1307.7126v3), Section 3. Written from the
# paper text only; the paper has no code. Pure Python 3 standard library.
#
# Model (Section 3, exponential iid): EWMA V_{n+1} = alpha V_n + lambda X_n, alpha = 1-lambda,
# headstart z, threshold A. X ~ Exp(1) under P_inf; under P_0, X ~ Exp(rate 1/(1+theta)).
# Integral equations (3.1)-(3.2), with c_inf = lambda and c_0 = lambda(1+theta):
#   f(x) = 1 + int_{alpha x}^{A} (1/c) exp(-(y - alpha x)/c) f(y) dy,   x in [0, A/alpha]
#   f(x) = 1 for alpha x > A.
# ARL = ell(0) with c = lambda; SADD = ADD_0 = delta(0) with c = lambda(1+theta) (Section 3.2).
#
# Solver: Nystrom on a uniform grid of nodes y_j = j*h on [0, A] with f(y) between nodes by
# piecewise-linear interpolation. The kernel weights are integrated exactly over each
# partial cell with 6-point Gauss-Legendre, so the lower limit alpha*x (which falls between
# nodes) is not discretised away. Cross-checked against the paper's ARL series (3.7)-(3.8).
import math

GL_X = [-0.9324695142031521, -0.6612093864662645, -0.2386191860831969,
         0.2386191860831969, 0.6612093864662645, 0.9324695142031521]
GL_W = [0.1713244923791704, 0.3607615730481386, 0.4679139345726910,
         0.4679139345726910, 0.3607615730481386, 0.1713244923791704]

def arl0_series(lam, A, nmax=120):
    """Paper eqs. (3.7)-(3.8) at z = 0: ell(0) = 1 + (1/lam) sum_n A^n [n-1]_alpha! / (n (n-1)!)."""
    alpha = 1.0 - lam
    total, qfac = 0.0, 1.0
    for n in range(1, nmax + 1):
        if n >= 2:
            qfac *= (1.0 - alpha ** (n - 1)) / lam
        term = (A ** n) * qfac / (n * math.factorial(n - 1))
        total += term
        if n > 5 and abs(term) < 1e-17 * max(1.0, abs(total)):
            break
    return 1.0 + total / lam

def solve_at_zero(c, lam, A, N):
    """Value f(0) of f(x) = 1 + int_{alpha x}^A (1/c) e^{-(y-alpha x)/c} f(y) dy."""
    alpha = 1.0 - lam
    h = A / (N - 1)
    ys = [j * h for j in range(N)]
    # W[i][j]: weight of the hat function at node j in the integral for node i
    W = [[0.0] * N for _ in range(N)]
    one = [1.0] * N
    for i in range(N):
        xi = ys[i]
        a = alpha * xi
        if a > A:
            continue  # f(x_i) = 1 exactly; row of W stays zero
        for k in range(N - 1):
            lo, hi = ys[k], ys[k + 1]
            lo2, hi2 = max(lo, a), min(hi, A)
            if hi2 <= lo2:
                continue
            half, mid = 0.5 * (hi2 - lo2), 0.5 * (hi2 + lo2)
            for gx, gw in zip(GL_X, GL_W):
                y = mid + half * gx
                kern = math.exp(-(y - a) / c) / c
                t = (y - lo) / h            # hat weights on [lo, hi]: node k weight (1-t), k+1 weight t
                W[i][k] += half * gw * kern * (1.0 - t)
                W[i][k + 1] += half * gw * kern * t
    # solve (I - W) f = 1 by Gaussian elimination with partial pivoting
    M = [[(1.0 if i == j else 0.0) - W[i][j] for j in range(N)] for i in range(N)]
    b = one[:]
    for col in range(N):
        piv = max(range(col, N), key=lambda r: abs(M[r][col]))
        M[col], M[piv] = M[piv], M[col]
        b[col], b[piv] = b[piv], b[col]
        p = M[col][col]
        for r in range(col + 1, N):
            f = M[r][col] / p
            if f != 0.0:
                Mr, Mc = M[r], M[col]
                for k2 in range(col, N):
                    Mr[k2] -= f * Mc[k2]
                b[r] -= f * b[col]
    x = [0.0] * N
    for r in range(N - 1, -1, -1):
        x[r] = (b[r] - sum(M[r][k2] * x[k2] for k2 in range(r + 1, N))) / M[r][r]
    return x[0]

def arl_numeric(lam, A, N):
    return solve_at_zero(lam, lam, A, N)

def sadd_numeric(lam, A, theta, N):
    return solve_at_zero(lam * (1.0 + theta), lam, A, N)

def threshold_for_arl(lam, gamma, hi=6.0):
    """A such that the ARL series (3.8) at z = 0 equals gamma (ARL increases in A)."""
    lo = 1e-6
    for _ in range(100):
        mid = 0.5 * (lo + hi)
        if arl0_series(lam, mid) < gamma:
            lo = mid
        else:
            hi = mid
    return 0.5 * (lo + hi)

def optimise_sadd(gamma, theta, N_search=121, N_final=241):
    """Minimise SADD over lambda with A(lambda) fixed by ARL = gamma (golden section on [0.20, 0.40])."""
    f = lambda lam: sadd_numeric(lam, threshold_for_arl(lam, gamma), theta, N_search)
    a, b = 0.20, 0.40
    g = (math.sqrt(5.0) - 1.0) / 2.0
    c, d = b - g * (b - a), a + g * (b - a)
    fc, fd = f(c), f(d)
    for _ in range(18):
        if fc < fd:
            b, d, fd = d, c, fc
            c = b - g * (b - a); fc = f(c)
        else:
            a, c, fc = c, d, fd
            d = a + g * (b - a); fd = f(d)
    lam = 0.5 * (a + b)
    A = threshold_for_arl(lam, gamma)
    return lam, A, sadd_numeric(lam, A, theta, N_final)

if __name__ == "__main__":
    # Reading check at the printed design (paper: lambda = 0.275, A = 2.07, gamma = 10^2)
    print("reading check: ARL series at (0.275, 2.07) =", round(arl0_series(0.275, 2.07), 4))
    print("reading check: A giving ARL=100 at lambda=0.275 =", round(threshold_for_arl(0.275, 100.0), 4))
    print("reading check: SADD at (0.275, 2.07), theta=0.5, N=241 =", round(sadd_numeric(0.275, 2.07, 0.5, 241), 4))
    lam, A, sadd = optimise_sadd(100.0, 0.5)
    print("optimum under ARL=100: lambda = %.4f, A = %.4f" % (lam, A))
    print("VALUE SADD, EWMA z=0, gamma=10^2, theta=0.5, Table 4.1(a) %.4f" % sadd)
