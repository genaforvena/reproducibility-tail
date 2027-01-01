# Second pass, different method and different start from the first pass (impl/fit.py):
# (a) log-likelihood and score at the paper's Table 2 vector, all 8 parameters;
# (b) profile fit: beta fixed at the paper's -0.87, the other 7 parameters by Newton
#     from zero, so the log-likelihood cost of the paper's beta is visible.
# (c) the fit of (b) is compared with the free ML fit from pass 1 (same rows).
import math
def ll_grad(b, mask=None):
    L = 0.0; g = [0.0]*8; H = [[0.0]*8 for _ in range(8)]
    for (x1,x2,x3,x4,z,s,n) in rows:
        if n == 0: continue
        xv = design(x1,x2,x3,x4,z)
        eta = sum(bi*xi for bi,xi in zip(b,xv))
        L += s*eta - n*math.log1p(math.exp(eta))
        p = 1/(1+math.exp(-eta))
        for i in range(8):
            g[i] += (s-n*p)*xv[i]
            for j in range(8): H[i][j] += n*p*(1-p)*xv[i]*xv[j]
    return L, g, H
paper = [1.19,-0.87,-0.57,-1.82,0.10,0.55,1.96,2.18]
L, g, _ = ll_grad(paper)
print(f"(a) paper Table 2 vector: logLik {L:.6f}; score = " + " ".join(f"{x:+.3f}" for x in g))
# (b) profile: beta fixed, Newton on the other parameters, start from zero
free = [0,2,3,4,5,6,7]
b = [0.0]*8; b[1] = -0.87
for it in range(100):
    L, g, H = ll_grad(b)
    Hf = [[H[i][j] for j in free] for i in free]; gf = [g[i] for i in free]
    # solve Hf d = gf by Gauss-Jordan
    n = len(gf); M = [Hf[i][:] + [gf[i]] for i in range(n)]
    for c in range(n):
        p_ = max(range(c,n), key=lambda r: abs(M[r][c])); M[c],M[p_] = M[p_],M[c]
        for r in range(n):
            if r != c:
                f = M[r][c]/M[c][c]
                for k in range(c,n+1): M[r][k] -= f*M[c][k]
    d = [M[i][n]/M[i][i] for i in range(n)]
    for i,di in zip(free,d): b[i] += di
    if max(abs(x) for x in d) < 1e-12: break
Lp, _, _ = ll_grad(b)
print(f"(b) profile fit with beta fixed at -0.87: logLik {Lp:.6f}; other parameters: " + " ".join(f"{b[i]:+.4f}" for i in free))
# (c) free ML from pass 1 (beta -0.778862) for comparison
ML = [1.127460,-0.778862,-0.624676,-1.742349,0.236418,0.632365,1.840849,2.016660]
Lm, _, _ = ll_grad(ML)
print(f"(c) pass-1 ML vector (beta {ML[1]:+.6f}): logLik {Lm:.6f}; difference from the paper-beta profile {Lm-Lp:.4f}")
