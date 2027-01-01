# Reimplementation (stdlib only) of model (1) of Yin & Wang (arXiv:1501.05128v1), Table 1 data.
# logit P(y=1) = a + b*z + t1*x1 + t2*x2 + t3*x3 + t4*x4 + t5*z*x2 + t6*z*x3
# Maximum likelihood by Newton-Raphson on the binomial counts. Cells with zero patients
# (blank in Table 1) contribute nothing; the reading is recorded in result.md.
import math, sys

# (x1,x2,x3,x4, z, successes, patients). Transcribed from the paper's Table 1 text.
rows = [
 (0,0,0,0, 1,0,3), (0,0,0,0, 0,3,4),
 (0,0,0,1, 1,1,1), (0,0,0,1, 0,3,4),
 (0,0,1,0, 1,8,8), (0,0,1,0, 0,6,7),
 (0,0,1,1, 1,1,1), (0,0,1,1, 0,0,0),   # z=0 cell blank in the paper -> 0 patients
 (0,1,0,0, 1,2,3), (0,1,0,0, 0,1,5),
 (0,1,0,1, 1,1,2), (0,1,0,1, 0,2,4),
 (0,1,1,0, 1,3,3), (0,1,1,0, 0,3,4),
 (0,1,1,1, 1,0,0), (0,1,1,1, 0,1,1),   # z=1 cell blank in the paper -> 0 patients
 (1,0,0,0, 1,3,8), (1,0,0,0, 0,1,2),
 (1,0,0,1, 1,1,1), (1,0,0,1, 0,3,3),
 (1,0,1,0, 1,6,6), (1,0,1,0, 0,1,1),
 (1,0,1,1, 1,3,3), (1,0,1,1, 0,0,1),
 (1,1,0,0, 1,5,8), (1,1,0,0, 0,2,7),
 (1,1,0,1, 1,6,9), (1,1,0,1, 0,1,2),
 (1,1,1,0, 1,0,2), (1,1,1,0, 0,0,2),
 (1,1,1,1, 1,1,1), (1,1,1,1, 0,0,3),
]
# x-row design: [1, z, x1, x2, x3, x4, z*x2, z*x3]
def design(x1,x2,x3,x4,z):
    return [1.0, float(z), float(x1), float(x2), float(x3), float(x4), float(z*x2), float(z*x3)]

K = 8
beta = [0.0]*K
def solve(A, b):
    n = len(b); M = [A[i][:] + [b[i]] for i in range(n)]
    for c in range(n):
        p = max(range(c, n), key=lambda r: abs(M[r][c])); M[c], M[p] = M[p], M[c]
        for r in range(n):
            if r != c:
                f = M[r][c] / M[c][c]
                for k in range(c, n+1): M[r][k] -= f*M[c][k]
    return [M[i][n]/M[i][i] for i in range(n)]
def inv(A):
    n = len(A); cols = []
    for j in range(n):
        e = [1.0 if i == j else 0.0 for i in range(n)]
        cols.append(solve(A, e))
    return [[cols[j][i] for j in range(n)] for i in range(n)]

for it in range(200):
    g = [0.0]*K; H = [[0.0]*K for _ in range(K)]
    for (x1,x2,x3,x4,z,s,n) in rows:
        if n == 0: continue
        xv = design(x1,x2,x3,x4,z)
        eta = sum(b*x for b,x in zip(beta,xv))
        p = 1.0/(1.0+math.exp(-eta))
        for i in range(K):
            g[i] += (s - n*p)*xv[i]
            for j in range(K):
                H[i][j] += n*p*(1-p)*xv[i]*xv[j]
    step = solve(H, g)
    beta = [b+d for b,d in zip(beta, step)]
    if max(abs(d) for d in step) < 1e-12: break

cov = inv(H)
names = ["alpha","beta","theta1","theta2","theta3","theta4","theta5","theta6"]
paper = [1.19,-0.87,-0.57,-1.82,0.10,0.55,1.96,2.18]
print("iterations", it+1, file=sys.stderr)
for nm, b, pv, c in zip(names, beta, paper, [cov[i][i] for i in range(K)]):
    print(f"{nm:7s} ML {b:+.6f}  paper(Table 2) {pv:+.2f}  sqrt(var) {math.sqrt(c):.4f}")
print(f"VALUE beta_ML {beta[1]:.6f}")
