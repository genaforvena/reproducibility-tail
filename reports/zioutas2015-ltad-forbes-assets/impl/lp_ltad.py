"""Reimplement the paper's LP-LTAD data transformation and LP (6)."""

import csv
import io
import math
import sys

import numpy as np
from scipy.optimize import linprog
from scipy.sparse import lil_matrix


TARGET = "Assets"
EPSILON = 1e-8
MAX_TRANSFORMS = 100


def load_matrix(text):
    rows = list(csv.DictReader(io.StringIO(text), delimiter="\t"))
    if len(rows) != 79:
        raise ValueError(f"expected 79 DASL rows, got {len(rows)}")
    columns = ["Assets", "Sales", "Market Value", "Profits", "Cash Flow", "Employees"]
    return np.array([[float(row[name]) for name in columns] for row in rows]), columns


def solve_lp(x, h):
    n, p = x.shape
    wi = 0
    mi = n
    di = n + p
    nv = n + p + n * p
    c = np.zeros(nv)
    c[di:] = 1.0
    a_ub = lil_matrix((2 * n * p, nv), dtype=float)
    b_ub = np.zeros(2 * n * p)
    row = 0
    for i in range(n):
        for j in range(p):
            d = di + i * p + j
            a_ub[row, wi + i] = x[i, j]
            a_ub[row, mi + j] = -1.0
            a_ub[row, d] = -1.0
            row += 1
            a_ub[row, wi + i] = -x[i, j]
            a_ub[row, mi + j] = 1.0
            a_ub[row, d] = -1.0
            row += 1
    a_eq = lil_matrix((1, nv), dtype=float)
    a_eq[0, :n] = 1.0
    result = linprog(
        c,
        A_ub=a_ub.tocsr(),
        b_ub=b_ub,
        A_eq=a_eq.tocsr(),
        b_eq=np.array([h], dtype=float),
        bounds=[(0.0, 1.0)] * n + [(None, None)] * p + [(0.0, None)] * (n * p),
        method="highs",
    )
    if not result.success:
        raise RuntimeError(f"LP-LTAD failed: {result.message}")
    return result.x[mi : mi + p], result.x[:n], result.fun


def main():
    if len(sys.argv) != 2:
        raise SystemExit("expected tab-separated DASL data as the only argument")
    original_x, columns = load_matrix(sys.argv[1])
    x = original_x.copy()
    h = math.ceil(x.shape[0] / 2)
    for iteration in range(1, MAX_TRANSFORMS + 1):
        m, weights, objective = solve_lp(x, h)
        residual = float(np.max(np.abs(m)))
        print(
            f"ITERATION {iteration} h={h} objective={objective:.12g} "
            f"max_abs_shift={residual:.12g} selected={int(np.count_nonzero(weights > 0.5))}"
        )
        if residual < EPSILON:
            selected = weights > 0.5
            if int(np.count_nonzero(selected)) != h:
                raise RuntimeError("LP-LTAD did not return an integral coverage vector")
            center = np.median(original_x[selected], axis=0)
            value = float(center[columns.index(TARGET)])
            print(f"VALUE lp_ltad_assets_location_millions {value:.12g}")
            return
        x -= m
    raise RuntimeError(f"did not reach epsilon={EPSILON} in {MAX_TRANSFORMS} transforms")


if __name__ == "__main__":
    main()
