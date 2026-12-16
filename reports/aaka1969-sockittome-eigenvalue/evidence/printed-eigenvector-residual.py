"""Recompute the p. 134 printed first-eigenvector residual.

This diagnostic uses only the printed matrix/eigenvector/eigenvalue literals;
it does not import or execute the paper reimplementation.
"""
from decimal import Decimal as D, getcontext

getcontext().prec = 40
lower = [
    ["-1.0093156105"],
    ["-1.3563472180e-2", "-7.9005287624e-1"],
    ["-9.6221940802e-2", "1.6836075824e-2", "-6.6654420166e-1"],
    ["-2.2899611665e-17", "-1.0347299216e-7", "-5.7793464233e-3", "-7.4985353594e-1"],
    ["-4.0857657661e-2", "-3.3444387292e-2", "-1.5544013632e-2", "-2.3622301329e-3", "-5.4624631916e-1"],
    ["5.0997761006e-2", "2.2749991389e-2", "-4.6191825230e-2", "3.0663544179e-8", "-2.8905222606e-2", "-5.6513611095e-1"],
    ["-7.8457909524e-3", "1.1816848633e-2", "3.6596426054e-2", "-9.4322057340e-9", "-2.3781998203e-1", "9.6237286505e-2", "-6.8955679819e-1"],
]
n = 7
matrix = [[D(0) for _ in range(n)] for _ in range(n)]
for i, row in enumerate(lower):
    for j, value in enumerate(row):
        matrix[i][j] = matrix[j][i] = D(value)

# Column 1 of VEC and first printed eigenvalue, transcribed from p. 134.
vector = list(map(D, [
    "1.391916324160e-1", "1.067299519666e-1", "-1.492811993683e-1",
    "1.513261096478e-3", "-4.823316319407e-1", "1.130761507433e-1",
    "3.401368909674e-1",
]))
eigenvalue = D("-4.5337250664946e-1")
residual = [
    sum(matrix[i][j] * vector[j] for j in range(n)) - eigenvalue * vector[i]
    for i in range(n)
]
print("residual_inf_norm", max(abs(value) for value in residual))
print("residual_components", *(str(value) for value in residual), sep="\n")
