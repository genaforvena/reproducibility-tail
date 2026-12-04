"""Reimplement CHICOM MODE=1 Test 1 from Gagunashvili (2011), Eqs. 6-7.

For unweighted entries, W_ji is the printed count and r_ji=1. The Eq. 6
objective reduces to sum_i c_i/p_i - (n1+n2), where
c_i = AEX_i**2/n1 + AMC_i**2/n2. Under sum_i p_i=1, its minimum is
(sum_i sqrt(c_i))**2 - (n1+n2). The values are transcribed from Section 3,
Test 1, arXiv:1105.1288v3, PDF p. 7.
"""
import math
import platform

first = [11.0, 58.0, 234.0, 102.0, 95.0]
second = [30.0, 119.0, 439.0, 182.0, 230.0]
n1, n2 = 500.0, 1000.0
coefficients = [x*x/n1 + y*y/n2 for x, y in zip(first, second)]
stat = math.fsum(math.sqrt(c) for c in coefficients) ** 2 - (n1 + n2)
print(f"ENV Python {platform.python_version()} math=stdlib")
print(f"VALUE Test 1 STAT {stat:.10f}")
