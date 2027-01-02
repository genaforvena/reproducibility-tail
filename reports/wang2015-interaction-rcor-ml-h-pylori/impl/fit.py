# Reimplementation (no authors' code exists; arXiv:1501.05119v1 gives only the text).
# Model (25): logit P(y=1) = a + b1 z1 + b2 z2 + b3 z1*z2 + t1 x1 + t2 x2 + t3 x3 + t4 z1*x2
# fitted by maximum likelihood to the binomial stratum counts of Table 1.
# Table 1 transcribed from the arXiv PDF text (page 14). Each cell is (successes, total) for
# treatment (z1, z2) = (therapy, environment). Blank cells in the printed table have no patients
# and contribute nothing to the likelihood, so they are omitted.
# Prints VALUE RCOR <exp(b3)> (pass 1, Newton-Raphson from zero), and pass 2 (Newton from the
# paper's Table 2 vector) as a second start; both must agree.
import math
import sys

T = [
    (0, 0, 0, {(0, 0): (3, 4), (0, 1): (6, 7), (1, 0): (0, 3), (1, 1): (8, 8)}),
    (0, 0, 1, {(0, 0): (3, 4), (1, 0): (1, 1), (1, 1): (1, 1)}),
    (0, 1, 0, {(0, 0): (1, 5), (0, 1): (3, 4), (1, 0): (2, 3), (1, 1): (3, 3)}),
    (0, 1, 1, {(0, 0): (2, 4), (1, 0): (1, 2), (1, 1): (1, 1)}),
    (1, 0, 0, {(0, 0): (1, 2), (0, 1): (1, 1), (1, 0): (3, 8), (1, 1): (6, 6)}),
    (1, 0, 1, {(0, 0): (3, 3), (0, 1): (0, 1), (1, 0): (1, 1), (1, 1): (3, 3)}),
    (1, 1, 0, {(0, 0): (2, 7), (0, 1): (0, 2), (1, 0): (5, 8), (1, 1): (0, 2)}),
    (1, 1, 1, {(0, 0): (1, 2), (0, 1): (0, 3), (1, 0): (6, 9), (1, 1): (1, 1)}),
]

CELLS = []
for x1, x2, x3, d in T:
    for (z1, z2), (s, n) in sorted(d.items()):
        CELLS.append((x1, x2, x3, z1, z2, s, n))
assert len(CELLS) == 30, len(CELLS)


def design(c):
    x1, x2, x3, z1, z2, _, _ = c
    return [1.0, z1, z2, z1 * z2, x1, x2, x3, z1 * x2]


def loglik(b):
    ll = 0.0
    for c in CELLS:
        x = design(c)
        eta = sum(bi * xi for bi, xi in zip(b, x))
        s, n = c[5], c[6]
        # log p = -log(1+exp(-eta)); log(1-p) = -log(1+exp(eta)), computed stably
        lp = -(math.log1p(math.exp(-eta)) if eta > -700 else -eta)
        lq = -(math.log1p(math.exp(eta)) if eta < 700 else eta)
        ll += s * lp + (n - s) * lq
    return ll


def score_info(b):
    k = len(b)
    g = [0.0] * k
    H = [[0.0] * k for _ in range(k)]
    for c in CELLS:
        x = design(c)
        eta = sum(bi * xi for bi, xi in zip(b, x))
        p = 1.0 / (1.0 + math.exp(-eta))
        s, n = c[5], c[6]
        r = s - n * p
        w = n * p * (1 - p)
        for i in range(k):
            g[i] += r * x[i]
            for j in range(k):
                H[i][j] += w * x[i] * x[j]
    return g, H


def solve(A, y):
    n = len(y)
    M = [row[:] + [y[i]] for i, row in enumerate(A)]
    for col in range(n):
        piv = max(range(col, n), key=lambda r: abs(M[r][col]))
        M[col], M[piv] = M[piv], M[col]
        for r in range(n):
            if r != col and M[col][col] != 0:
                f = M[r][col] / M[col][col]
                for cc in range(col, n + 1):
                    M[r][cc] -= f * M[col][cc]
    return [M[i][n] / M[i][i] for i in range(n)]


def newton(b, label):
    for it in range(1, 101):
        g, H = score_info(b)
        step = solve(H, g)
        b = [bi + si for bi, si in zip(b, step)]
        m = max(abs(s) for s in step)
        print(f"{label} iter {it}: max|step|={m:.3e} loglik={loglik(b):.10f}")
        if m < 1e-12:
            break
    g, _ = score_info(b)
    print(f"{label} final score max|g|={max(abs(v) for v in g):.3e}")
    return b


NAMES = ["alpha", "beta1", "beta2", "beta3", "theta1", "theta2", "theta3", "theta4"]
PAPER = [1.19, -0.87, 0.10, 2.18, -0.57, -1.82, 0.55, 1.96]  # Table 2 (model 25)

print(f"cells used: {len(CELLS)} (30 non-blank of the 16x4 printed table)")
b1 = newton([0.0] * 8, "pass1 from zero")
for n_, v in zip(NAMES, b1):
    print(f"  {n_} = {v:.10f}")
print(f"  RCOR = exp(beta3) = {math.exp(b1[3]):.10f}")
print(f"VALUE RCOR {math.exp(b1[3]):.10f}")

b2 = newton(PAPER[:], "pass2 from Table 2")
print(f"  RCOR = exp(beta3) = {math.exp(b2[3]):.10f}")
print(f"VALUE RCOR_pass2 {math.exp(b2[3]):.10f}")
print(f"max|beta(pass1)-beta(pass2)| = {max(abs(a - b) for a, b in zip(b1, b2)):.3e}")
