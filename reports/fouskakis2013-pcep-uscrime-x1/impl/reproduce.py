#!/usr/bin/env python3
"""Exhaustive PCEP inclusion probabilities for the paper's UScrime example.

Reimplementation of Fouskakis and Ntzoufras (2013), Sections 2 and 4.4:
use the analytic multivariate-t marginal likelihood and enumerate all 2^15
predictor models.  The formula for the PCEP coefficient covariance is the
one displayed in the paper's comparison section; defaults are delta=n*=n,
g0=n^2, a=b=0.01, with the constant model as m0.
"""
import csv
import itertools
import math
import os
from pathlib import Path

import numpy as np


def load_data(path):
    with open(path, newline="") as handle:
        rows = list(csv.DictReader(handle))
    if len(rows) != 47:
        raise ValueError(f"expected 47 states, got {len(rows)}")
    names = ["M", "So", "Ed", "Po1", "Po2", "LF", "M.F", "Pop", "NW",
             "U1", "U2", "GDP", "Ineq", "Prob", "Time"]
    raw = np.array([[float(row[name]) for name in names] for row in rows])
    y = np.array([float(row["y"]) for row in rows])
    # Section 7.2: log-transform all variables except the Southern-state
    # indicator X2 (So), then center every column including the response.
    transformed = raw.copy()
    for j, name in enumerate(names):
        if name != "So":
            if np.any(transformed[:, j] <= 0):
                raise ValueError(f"nonpositive value before log transform: {name}")
            transformed[:, j] = np.log(transformed[:, j])
    transformed -= transformed.mean(axis=0)
    y = np.log(y)
    y -= y.mean()
    # Include the constant model column in every regression model.  It is
    # orthogonal to centered covariates and represents the paper's m0.
    x = np.column_stack((np.ones(len(y)), transformed))
    return x, y


def run(path):
    x, y = load_data(path)
    n, p_plus_intercept = x.shape
    p = p_plus_intercept - 1
    delta = float(n)
    g0 = float(n * n)
    a = b = 0.01
    w = g0 / (g0 + delta)

    gram = x.T @ x
    xy = x.T @ y
    yy = float(y @ y)
    model_log_marginal = np.empty(1 << p)
    x1_included = np.zeros(1 << p, dtype=bool)

    for mask in range(1 << p):
        selected = [0] + [j + 1 for j in range(p) if mask & (1 << j)]
        g = gram[np.ix_(selected, selected)]
        c = xy[selected]
        d = len(selected)

        # Paper's PCEP covariance:
        # Sigma = delta {X' [w^-1 I - (delta Lambda0* + w H_l*)^-1] X}^-1.
        # With X_l containing the constant model and centered covariates,
        # delta Lambda0* + w H_l* = I + w(H_l - H0).  Its eigenvalues on
        # span(X_l) are 1 for H0 and 1+w on the remaining model subspace.
        # Thus Sigma^-1 = [X'X/(w(1+w)) - w X'H0X/(1+w)] / delta.
        h0 = np.zeros_like(g)
        h0[0, 0] = n
        sigma_inv = (g / (w * (1.0 + w)) - (w / (1.0 + w)) * h0) / delta

        sign0, logdet_sigma_inv = np.linalg.slogdet(sigma_inv)
        sign1, logdet_post_precision = np.linalg.slogdet(sigma_inv + g)
        if sign0 <= 0 or sign1 <= 0:
            raise ArithmeticError(f"non-positive precision determinant for mask {mask}")
        logdet_marginal_scale = logdet_post_precision - logdet_sigma_inv
        posterior_quad = yy - float(c @ np.linalg.solve(sigma_inv + g, c))
        if posterior_quad <= 0:
            raise ArithmeticError(f"non-positive residual quadratic for mask {mask}")
        model_log_marginal[mask] = (
            -0.5 * logdet_marginal_scale
            - (n / 2.0 + a) * math.log(2.0 * b + posterior_quad)
        )
        x1_included[mask] = bool(mask & 1)

    shift = float(model_log_marginal.max())
    weights = np.exp(model_log_marginal - shift)
    inclusion = float(weights[x1_included].sum() / weights.sum())
    print(f"VALUE PCEP posterior inclusion probability for X1 {inclusion:.12f}")


if __name__ == "__main__":
    run(os.environ.get("USCRIME_CSV", "/work/UScrime.csv"))
