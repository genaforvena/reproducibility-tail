# Reimplementation of the registered metric from the paper's text (arXiv:1505.07519v2, eq. before Table 1,
# and the t(k_m) bound in Section 4). Not the authors' code: the authors' archive contains MaxConvolution.py only.
# v = (1, a, b): v_1 fixed at 1, a and b in [0, 1], denominator nonzero.
# S_q = sum_i v_i^q; A = S2*S3 - S1*S4; disc = A^2 - 4*(S1*S3 - S2^2)*(S2*S4 - S3^2);
# t = (A + sqrt(disc)) / (2*(S2^2 - S1*S3))   (denominator as printed in the paper)
# Sign variant: the paper's text also says 2*gamma2 >= 0 with gamma2 = S1*S3 - S2^2, which would flip the denominator;
# sign=-1 evaluates that alternative. Both are reported.
import math, sys

def S(v, q):
    return sum(x ** q for x in v)

def t(a, b, sign=1):
    v = (1.0, a, b)
    S1, S2, S3, S4 = S(v, 1), S(v, 2), S(v, 3), S(v, 4)
    A = S2 * S3 - S1 * S4
    disc = A * A - 4 * (S1 * S3 - S2 * S2) * (S2 * S4 - S3 * S3)
    D = sign * 2 * (S2 * S2 - S1 * S3)
    if disc < 0 or abs(D) < 1e-12:
        return None
    return (A + math.sqrt(disc)) / D

def scan_grid(sign, N):
    vals = []
    for i in range(0, N + 1):
        for j in range(0, N + 1):
            r = t(i / N, j / N, sign)
            if r is not None:
                vals.append((r, i / N, j / N))
    vals.sort()
    return vals

def main():
    print("== 1. grid over the registered domain, paper sign (sign=+1), 401x401 including boundary")
    for sign in (1, -1):
        vals = scan_grid(sign, 400)
        print(f"sign={sign:+d} valid={len(vals)} min={vals[0][0]:.9f} at a={vals[0][1]} b={vals[0][2]} "
              f"max={vals[-1][0]:.9f} at a={vals[-1][1]} b={vals[-1][2]}")
    print("== 2. values at points approaching the corner (a=b=eps), paper sign")
    for eps in (1e-2, 1e-3, 1e-4, 1e-5):
        print(f"a=b={eps:g}: t={t(eps, eps, 1)}")
    print("== 3. interior-only grid (open box, 1000x1000 step), paper sign")
    N = 1000
    vals = []
    for i in range(1, N):
        for j in range(1, N):
            r = t(i / N, j / N, 1)
            if r is not None:
                vals.append((r, i / N, j / N))
    vals.sort()
    near = [x for x in vals if abs(x[0] - 0.935537) <= 2e-4]
    print(f"interior valid={len(vals)} min={vals[0][0]:.9f} at a={vals[0][1]} b={vals[0][2]} max={vals[-1][0]:.9f}")
    print(f"points within 2e-4 of paper value 0.935537: {len(near)}")
    print("== 4. interior grid local minima (N=300, 8-neighbourhood), paper sign")
    N = 300
    g = [[t(i / N, j / N, 1) for j in range(N + 1)] for i in range(N + 1)]
    locs = []
    for i in range(1, N):
        for j in range(1, N):
            x = g[i][j]
            if x is None:
                continue
            nb = [g[i + di][j + dj] for di in (-1, 0, 1) for dj in (-1, 0, 1) if (di, dj) != (0, 0)]
            if all(n is not None and x <= n for n in nb):
                locs.append((round(x, 6), i / N, j / N))
    print(f"interior local minima: {len(locs)} {locs[:5]}")

if __name__ == "__main__":
    main()
