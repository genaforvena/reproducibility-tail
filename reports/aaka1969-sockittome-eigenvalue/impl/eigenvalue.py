"""Largest eigenvalue of the symmetric 7x7 matrix printed on paper p. 134.

Transcribed from Beck and Zare (1969), TEST RUN OUTPUT. The paper's own
Fortran archive was unavailable; this implementation is a reimplementation.
"""

MATRIX_LOWER = [
    [-1.0093156105e0],
    [-1.3563472180e-2, -7.9005287624e-1],
    [-9.6221940802e-2, 1.6834075824e-2, -6.6654420166e-1],
    [-2.2699411665e-31, -1.0341499216e-7, -5.7193464233e-3, -7.4545353594e-1],
    [-4.1657657661e-2, -3.3444387292e-2, -1.5544013632e-2,
     -2.3622301329e-3, -5.4544631916e-1],
    [5.0997761004e-2, 2.2749991389e-2, -4.6191625230e-2,
     3.0663544179e-8, -2.6905222606e-2, -5.6513611095e-1],
    [-7.8457909524e-3, 1.1816848633e-2, 3.6596426054e-2,
     -9.4322057340e-9, -2.3781998203e-1, 9.6237286505e-2,
     -6.8955679819e-1],
]


def largest_eigenvalue(matrix):
    """Jacobi rotations for a real symmetric matrix; return its max eigenvalue."""
    a = [row[:] for row in matrix]
    n = len(a)
    for _ in range(1000 * n * n):
        p, q = max(((i, j) for i in range(n) for j in range(i + 1, n)),
                   key=lambda ij: abs(a[ij[0]][ij[1]]))
        if abs(a[p][q]) < 1e-15:
            break
        tau = (a[q][q] - a[p][p]) / (2.0 * a[p][q])
        t = (1.0 if tau >= 0 else -1.0) / (abs(tau) + (1.0 + tau * tau) ** 0.5)
        c = 1.0 / (1.0 + t * t) ** 0.5
        s = t * c
        app, aqq, apq = a[p][p], a[q][q], a[p][q]
        a[p][p] = app - t * apq
        a[q][q] = aqq + t * apq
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

print(f"VALUE largest_eigenvalue {largest_eigenvalue(matrix):.15g}")
