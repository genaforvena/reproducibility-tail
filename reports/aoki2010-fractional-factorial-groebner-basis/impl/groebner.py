#!/usr/bin/env python3
"""Exact lex Groebner basis for Aoki & Takemura (2010), Example 2.1.

The generators are transcribed from equations (4) and the displayed design ideal
in the paper. Coefficients are Fractions; monomials use lex order x1 > ... > x7.
"""
from fractions import Fraction
from functools import reduce
from math import lcm

N = 7
ONE = (0,) * N

def mon(i, power=1):
    a = [0] * N
    a[i - 1] = power
    return tuple(a)

def mprod(*ms):
    return tuple(sum(values) for values in zip(*ms))

def poly(*terms):
    # terms are (coefficient, monomial); discard exact zero coefficients.
    out = {}
    for c, m in terms:
        out[m] = out.get(m, Fraction(0)) + Fraction(c)
    return {m: c for m, c in out.items() if c}

def lead(p):
    return max(p)

def clean(p):
    return {m: c for m, c in p.items() if c}

def subtract_scaled(p, q, scale, shift):
    out = dict(p)
    for m, c in q.items():
        target = tuple(a + b for a, b in zip(m, shift))
        out[target] = out.get(target, Fraction(0)) - scale * c
    return clean(out)

def divides(a, b):
    return all(x <= y for x, y in zip(a, b))

def quotient_monomial(a, b):
    return tuple(y - x for x, y in zip(a, b))

def reduce_poly(p, basis):
    p = clean(p)
    rem = {}
    while p:
        lm, lc = lead(p), p[lead(p)]
        for g in basis:
            gm, gc = lead(g), g[lead(g)]
            if divides(gm, lm):
                p = subtract_scaled(p, g, lc / gc, quotient_monomial(gm, lm))
                break
        else:
            rem[lm] = lc
            del p[lm]
    return clean(rem)

def monic(p):
    if not p:
        return p
    c = p[lead(p)]
    return {m: v / c for m, v in p.items()}

def s_polynomial(f, g):
    fm, gm = lead(f), lead(g)
    common = tuple(max(a, b) for a, b in zip(fm, gm))
    fq, gq = quotient_monomial(fm, common), quotient_monomial(gm, common)
    return subtract_scaled(subtract_scaled({}, f, -Fraction(1, 1) / f[fm], fq), g,
                           Fraction(1, 1) / g[gm], gq)

def groebner(generators):
    basis = [monic(p) for p in generators]
    pairs = [(i, j) for i in range(len(basis)) for j in range(i)]
    while pairs:
        i, j = pairs.pop(0)
        r = reduce_poly(s_polynomial(basis[i], basis[j]), basis)
        if r:
            r = monic(r)
            k = len(basis)
            basis.append(r)
            pairs.extend((k, j0) for j0 in range(k))
    # Minimalize leading terms, then fully reduce each polynomial by the rest.
    minimal = []
    for i, g in enumerate(basis):
        gm = lead(g)
        if not any(i != j and divides(lead(h), gm) for j, h in enumerate(basis)):
            minimal.append(g)
    reduced = []
    for i, g in enumerate(minimal):
        reduced.append(monic(reduce_poly(g, minimal[:i] + minimal[i + 1:])))
    return sorted(reduced, key=lambda p: lead(p), reverse=True)

def fmt_monomial(m):
    bits = [f"x{i+1}" + (f"^{e}" if e != 1 else "")
            for i, e in enumerate(m) if e]
    return " ".join(bits) if bits else "1"

def fmt_poly(p):
    pieces = []
    for m in sorted(p, reverse=True):
        c = p[m]
        sign = "-" if c < 0 else "+"
        a = abs(c)
        coeff = "" if a == 1 and m != ONE else str(a)
        mon_text = "" if m == ONE else fmt_monomial(m)
        term = " ".join(x for x in (coeff, mon_text) if x)
        pieces.append((sign, term))
    if not pieces:
        return "0"
    first_sign, first_term = pieces[0]
    return ("-" if first_sign == "-" else "") + first_term + "".join(f" {s} {t}" for s, t in pieces[1:])

# I(F) from the paper's displayed generators: x_i^2 - 1 and four defining relations.
generators = [poly((1, mon(i, 2)), (-1, ONE)) for i in range(1, 8)] + [
    poly((1, mprod(mon(1), mon(2), mon(3))), (1, ONE)),
    poly((1, mprod(mon(1), mon(4), mon(5))), (1, ONE)),
    poly((1, mprod(mon(2), mon(4), mon(6))), (1, ONE)),
    poly((1, mprod(mon(1), mon(2), mon(4), mon(7))), (-1, ONE)),
]

result = groebner(generators)
for p in result:
    print(fmt_poly(p))
print(f"VALUE basis_polynomials {len(result)}")
