"""Largest eigenvalue of the symmetric 7x7 matrix printed on paper p. 134.

Transcribed from Beck and Zare (1969), TEST RUN OUTPUT. The paper's own
Fortran archive was unavailable; this implementation is a reimplementation.
"""

MATRIX_LOWER = [
    [-1.0093156105e0],
    [-1.3563472180e-2, -7.9005287624e-1],
    [-9.6221940802e-2, 1.6836075824e-2, -6.6654420166e-1],
    [-2.2899611665e-17, -1.0347299216e-7, -5.7793464233e-3, -7.4985353594e-1],
    [-4.0857657661e-2, -3.3444387292e-2, -1.5544013632e-2,
     -2.3622301329e-3, -5.4624631916e-1],
    [5.0997761004e-2, 2.2749991389e-2, -4.6191825230e-2,
     3.0663544179e-8, -2.8905222606e-2, -5.6513611095e-1],
    [-7.8457909524e-3, 1.1816848633e-2, 3.6596426054e-2,
     -9.4322057340e-9, -2.3781998203e-1, 9.6237286505e-2,
     -6.8955679819e-1],
]


def largest_eigenvalue(matrix):
    """Jacobi rotations for a real symmetric matrix; return its max eigenvalue."""
    a = [row[:] for row in matrix]
    n = len(a)
    from math import atan2, cos, sin
    for _ in range(1000 * n * n):
        p, q = max(((i, j) for i in range(n) for j in range(i + 1, n)),
                   key=lambda ij: abs(a[ij[0]][ij[1]]))
        if abs(a[p][q]) < 1e-15:
            break
        theta = 0.5 * atan2(2.0 * a[p][q], a[q][q] - a[p][p])
        c, s = cos(theta), sin(theta)
        app, aqq, apq = a[p][p], a[q][q], a[p][q]
        a[p][p] = c * c * app - 2.0 * c * s * apq + s * s * aqq
        a[q][q] = s * s * app + 2.0 * c * s * apq + c * c * aqq
        a[p][q] = a[q][p] = 0.0
        for k in range(n):
            if k in (p, q):
                continue
            akp, akq = a[k][p], a[k][q]
            a[k][p] = a[p][k] = c * akp - s * akq
            a[k][q] = a[q][k] = s * akp + c * akq
    else:
        raise ArithmeticError("Jacobi iteration did not converge")
    return max(a[i][i] for i in range(n))


matrix = [[0.0] * 7 for _ in range(7)]
for i, row in enumerate(MATRIX_LOWER):
    for j, value in enumerate(row):
        matrix[i][j] = matrix[j][i] = value

def shifted_power_value(matrix):
    n = len(matrix)
    vector = [1.0] * n
    for _ in range(10000):
        product = [sum((matrix[i][j] + (2.0 if i == j else 0.0)) * vector[j]
                       for j in range(n)) for i in range(n)]
        scale = max(abs(value) for value in product)
        updated = [value / scale for value in product]
        if max(abs(updated[i] - vector[i]) for i in range(n)) < 1e-14:
            vector = updated
            break
        vector = updated
    return sum(vector[i] * sum(matrix[i][j] * vector[j] for j in range(n))
               for i in range(n)) / sum(value * value for value in vector)


def decimal_power_value():
    from decimal import Decimal, getcontext
    getcontext().prec = 60
    n = len(MATRIX_LOWER)
    precise = [[Decimal(0)] * n for _ in range(n)]
    for i, row in enumerate(MATRIX_LOWER):
        for j, value in enumerate(row):
            precise[i][j] = precise[j][i] = Decimal(str(value))
    vector = [Decimal(1)] * n
    shift = Decimal(2)
    for _ in range(10000):
        product = [sum((precise[i][j] + (shift if i == j else 0)) * vector[j]
                       for j in range(n)) for i in range(n)]
        scale = max(abs(value) for value in product)
        updated = [value / scale for value in product]
        if max(abs(updated[i] - vector[i]) for i in range(n)) < Decimal("1e-50"):
            vector = updated
            break
        vector = updated
    numerator = sum(vector[i] * sum(precise[i][j] * vector[j] for j in range(n))
                    for i in range(n))
    return numerator / sum(value * value for value in vector)


import sys
if sys.argv[1:] == ["--decimal"]:
    value = decimal_power_value()
    print(f"VALUE largest_eigenvalue {value}")
else:
    value = largest_eigenvalue(matrix)
    if abs(value - shifted_power_value(matrix)) > 1e-12:
        raise ArithmeticError("Jacobi and shifted power iteration disagree")
    print(f"VALUE largest_eigenvalue {value:.15g}")
