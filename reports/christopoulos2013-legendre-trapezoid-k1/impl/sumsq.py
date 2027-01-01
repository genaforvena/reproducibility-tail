# Cross-check of the reading of eq. (23): Table 2 prints the total sum of squares over the
# 629 data points, [-1,1] x [-1,1] = 218.869 (P_k), 219.183 (scaled P-tilde_k), 219.095 (OLS).
# Compute sum y_i^2 and sum (y_i - mean)^2 for the as-printed reading of eq. (23).
import math
n = 629; N = n - 1
xs = [-math.pi + 2*math.pi*i/N for i in range(n)]
ys = [math.sin(3*x)*math.cos(5*x)*math.exp(-x) + 3*math.sin(math.pi*x)*math.exp(x/2) for x in xs]
m = sum(ys)/n
print("sum y^2 = %.3f" % sum(y*y for y in ys))
print("sum (y-mean)^2 = %.3f" % sum((y-m)**2 for y in ys))
print("min y = %.4f max y = %.4f" % (min(ys), max(ys)))
