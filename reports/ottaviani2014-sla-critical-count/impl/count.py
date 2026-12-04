import sympy as s

a,b=s.symbols('a b')
U=[[-59,11,59],[11,59,-59],[59,-59,11]]
W=[[9,6,1],[6,1,9],[1,9,6]]
left=[1,a,b]
right=[]
for j in range(3):
    den=sum(W[i][j]*left[i]**2 for i in range(3))
    num=sum(W[i][j]*left[i]*U[i][j] for i in range(3))
    right.append(num/den)
f=sum(W[i][j]*(left[i]*right[j]-U[i][j])**2 for i in range(3) for j in range(3))
# Envelope theorem: right_j solves the three right-factor stationarity equations.
eqs=[s.factor(s.together(s.diff(f,x))) for x in (a,b)]
nums=[s.fraction(x)[0] for x in eqs]
print('degrees', [s.Poly(x,a,b).total_degree() for x in nums])
g=s.groebner(nums,a,b,order='lex')
print('basis',len(g.polys),'zero-dimensional',g.is_zero_dimensional)
print('basis polynomials')
for q in g.polys: print(s.factor(q.as_expr()))
if g.is_zero_dimensional:
    h=next((s.Poly(q.as_expr(),a) for q in g.polys if not q.as_expr().has(b)),None)
    if h is not None:
        print('eliminant_degree',h.degree())
        print('real_a_roots',len(s.polys.polytools.intervals(h,eps=s.Rational(1,10**20))))
    sol=s.solve_poly_system(list(g.polys),a,b)
    print('solutions',None if sol is None else len(sol))
    if sol:
        print('exact-real',sum(1 for z in sol if all(v.is_real for v in z)))
