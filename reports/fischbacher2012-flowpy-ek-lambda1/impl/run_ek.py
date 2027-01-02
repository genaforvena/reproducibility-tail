# CC0. Written by the rerun mind from the paper's text (FlowPy.tex, section
# "System of coupled ordinary differential equations", table of E_k against
# lambda_Lambda). It changes no authors' file: it imports the shipped FlowPy
# package, uses the shipped anharmonic_oscillator equations verbatim, and only
# sets the starting value of lambda at the cut-off scale (FLOWSTART lambda)
# to the paper's lambda_Lambda. The flow range is the shipped default
# (ks=grange(1e5,1e-3,20), flowproblem's own default argument).
#
# Usage (inside the sandbox, from the directory holding anc/):
#   python run_ek.py LAMBDA_LAMBDA
# Prints: VALUE FlowPy E_k at lambda Lambda = <LAMBDA> <E at the last flow point, x=0>
# (the name is the claim name in result.json; the earlier runs printed E_k_lambda_Lambda_1)
import sys
import FlowPy

lam = float(sys.argv[1])

aho_eqns = """
	d/dk E(k,x)=(1/pi)*(k^2/(k^2+omega(k,x))-1);
	d/dk omega(k,x)=-k^2*lambda(k,x)/(pi*(k^2+omega(k,x))^2);
	d/dk lambda(k,x)=(6/pi)*k^2/(k^2+omega(k,x))^3*lambda(k,x)^2;

#specifying the starting conditions:
FLOWSTART E(k,x)=0;
FLOWSTART omega(k,x)=1;
FLOWSTART lambda(k,x)=%r;

# === Parameters ===
pi=3.141592653589793;
""" % lam

xs = [-2, -1, 0, 1, 2]

fp = FlowPy.flowproblem("anharmonic_oscillator_lam%g" % lam,
                        xs=xs,
                        equations=aho_eqns,
                        decide_iterate=FlowPy.make_lhs_iterator(loops=0),
                        # Compiler call: the shipped default names /usr/include/python$V,
                        # which is not where the sandbox's Python 2.7 headers live (/work/py2b, prepare.sh). Only the
                        # include path changes; no source file is edited.
                        cc_call="gcc 2>$F.cc_log -I /work/py2b/include/python$V -fPIC -shared -o $F.so $F.c",
                        verbose=0)
fp.flow()
E_end = fp.ys[0][xs.index(0)]
print("k_end=%r k_start=%r" % (fp.k_end, fp.k_start))
print("VALUE FlowPy E_k at lambda Lambda = %g %.9f" % (lam, E_end))
