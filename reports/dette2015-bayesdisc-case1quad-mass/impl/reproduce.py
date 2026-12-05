"""Independent numerical implementation from Dette et al. (2015), §§2–4."""
import json
import math
import sys

import numpy as np
from scipy.optimize import minimize
from scipy.signal import find_peaks


def kl(x, a, b):
    """KL(f1 || f2), using log-normal model and response variance v^2=1 (4.3)(1)."""
    eta1 = x / (1.0 + x) + x
    eta2 = a * x / (b + x)
    if np.any(eta2 <= 0.0):
        return np.full_like(np.asarray(x, dtype=float), np.inf)
    s1 = np.log1p(1.0 / eta1**2)
    s2 = np.log1p(1.0 / eta2**2)
    mu1 = np.log(eta1) - 0.5 * s1
    mu2 = np.log(eta2) - 0.5 * s2
    # Follow the printed specialization in Eq. (3.4) exactly: its variance ratio
    # and mean-square denominator are expressed relative to model 1.
    return 0.5 * (np.log(s1 / s2) + s2 / s1 + (mu1 - mu2) ** 2 / s1 - 1.0)


def fit_alt(x, w, starts=None):
    if starts is None:
        starts = ((1.0, 0.2), (1.5, 0.5), (2.0, 1.0), (3.0, 2.0), (5.0, 4.0))

    def objective(z):
        a, b = np.exp(z)
        return float(np.dot(w, kl(x, a, b)))

    best = None
    for a0, b0 in starts:
        res = minimize(objective, np.log([a0, b0]), method="L-BFGS-B",
                       bounds=((-15, 15), (-15, 15)),
                       options={"ftol": 1e-14, "gtol": 1e-9, "maxiter": 500})
        if best is None or res.fun < best.fun:
            best = res
    a, b = np.exp(best.x)
    return float(best.fun), float(a), float(b)


def criterion(x, w):
    return fit_alt(x, w)[0]


def optimize_weights(x, w0):
    def objective(w):
        return -criterion(x, w)
    cons = ({"type": "eq", "fun": lambda w: np.sum(w) - 1.0},)
    res = minimize(objective, w0, method="SLSQP", bounds=[(0.0, 1.0)] * len(x),
                   constraints=cons, options={"ftol": 1e-13, "maxiter": 300})
    if not res.success and abs(np.sum(res.x) - 1.0) > 1e-8:
        raise RuntimeError("weight optimization failed: " + res.message)
    w = np.maximum(res.x, 0.0)
    w /= np.sum(w)
    keep = w > 1e-9
    return x[keep], w[keep], res.message


def local_maxima(grid, values, x, w):
    ids, _ = find_peaks(values)
    candidates = [0, len(grid) - 1, *ids.tolist()]
    out = []
    for i in candidates:
        lo = grid[max(0, i - 1)]
        hi = grid[min(len(grid) - 1, i + 1)]
        if lo == hi:
            out.append((grid[i], values[i]))
            continue
        opt = minimize(lambda z: -float(psi(np.array([z[0]]), x, w)[0]),
                       np.array([grid[i]]), method="L-BFGS-B", bounds=[(lo, hi)],
                       options={"ftol": 1e-14, "maxiter": 100})
        out.append((float(opt.x[0]), float(-opt.fun)))
    return sorted(out)


def psi(points, x, w):
    _, a, b = fit_alt(x, w)
    return kl(np.asarray(points), a, b)


def main():
    grid = np.linspace(0.1, 5.0, 801)
    x = np.array([0.1, 5.0])
    w = np.array([0.5, 0.5])
    trace = []
    for step in range(40):
        x, w, msg = optimize_weights(x, w)
        g = criterion(x, w)
        maxima = local_maxima(grid, psi(grid, x, w), x, w)
        largest_x, largest = max(maxima, key=lambda pair: pair[1])
        trace.append({"step": step, "supports": x.tolist(), "weights": w.tolist(),
                      "criterion": g, "largest_psi": largest, "at": largest_x,
                      "weight_status": msg})
        if largest - g < 2e-8:
            break
        if np.min(np.abs(x - largest_x)) > 1e-5:
            x = np.append(x, largest_x)
            w = np.append(w, 1e-4)
            w /= w.sum()
        else:
            break
    order = np.argsort(x)
    x, w = x[order], w[order]
    print("VALUE case1_quad_weight_at_x_0_130 %.12g" % w[np.argmin(np.abs(x - 0.13))])
    print("SUPPORTS", json.dumps({"x": x.tolist(), "weights": w.tolist(),
                                  "criterion": criterion(x, w), "steps": len(trace),
                                  "trace": trace}))


if __name__ == "__main__":
    main()
