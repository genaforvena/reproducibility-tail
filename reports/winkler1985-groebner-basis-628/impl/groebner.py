#!/usr/bin/env python3
"""Exact Buchberger calculation for Algorithm 628, Section 3, Example 1.

System transcribed from the paper's Section 3, Example 1 (scout's paper-PDF
transcription, DM #367): 4*x^2 + x*y^2 - z + 1/4,
2*x + y^2*z + 1/2, and -x^2*z + x/2 + y^2. The paper specifies
lexicographic order and names x,y,z; x > y > z is inferred from its displayed
univariate polynomial in z. All arithmetic below is exact over Q.
"""

from fractions import Fraction as F
from itertools import combinations

N = 3  # exponent slots are x, y, z, in that lexicographic priority


def clean(p):
    return {m: F(c) for m, c in p.items() if c}


def add(a, b, scale=F(1)):
    out = dict(a)
    for m, c in b.items():
        out[m] = out.get(m, F(0)) + scale * c
    return clean(out)


def scale_monomial(p, monomial, factor):
    out = {}
    for m, c in p.items():
        out[tuple(x + y for x, y in zip(m, monomial))] = c * factor
    return clean(out)


def leading(p):
    m = max(p)
    return m, p[m]


def divides(a, b):
    return all(x <= y for x, y in zip(a, b))


def subtract_multiple(p, g, monomial, factor):
    return add(p, scale_monomial(g, monomial, factor), F(-1))


def remainder(p, basis):
    p = clean(p)
    r = {}
    while p:
        m, c = leading(p)
        for g in basis:
            gm, gc = leading(g)
            if divides(gm, m):
                delta = tuple(x - y for x, y in zip(m, gm))
                p = subtract_multiple(p, g, delta, c / gc)
                break
        else:
            r[m] = c
            del p[m]
    return clean(r)


def monic(p):
    if not p:
        return p
    _, c = leading(p)
    return {m: v / c for m, v in p.items()}


def s_polynomial(f, g):
    fm, fc = leading(f)
    gm, gc = leading(g)
    lcm = tuple(max(x, y) for x, y in zip(fm, gm))
    fd = tuple(x - y for x, y in zip(lcm, fm))
    gd = tuple(x - y for x, y in zip(lcm, gm))
    return add(scale_monomial(f, fd, F(1, 1) / fc),
               scale_monomial(g, gd, F(1, 1) / gc), F(-1))


def buchberger(generators):
    basis = [monic(clean(g)) for g in generators]
    pairs = list(combinations(range(len(basis)), 2))
    cursor = 0
    while cursor < len(pairs):
        i, j = pairs[cursor]
        cursor += 1
        h = remainder(s_polynomial(basis[i], basis[j]), basis)
        if h:
            h = monic(h)
            k = len(basis)
            basis.append(h)
            pairs.extend((i, k) for i in range(k))

    # Reduce each element by the others to obtain a reduced Gröbner basis.
    reduced = []
    for i, g in enumerate(basis):
        others = [h for j, h in enumerate(basis) if j != i]
        h = remainder(g, others)
        if h:
            h = monic(h)
            if h not in reduced:
                reduced.append(h)
    return sorted(reduced, key=lambda p: leading(p)[0], reverse=True)


def fmt_term(m, c):
    names = ("x", "y", "z")
    factors = [name if power == 1 else f"{name}^{power}"
               for name, power in zip(names, m) if power]
    body = "*".join(factors) if factors else "1"
    return f"{c}*{body}"


def fmt_poly(p):
    terms = [fmt_term(m, p[m]) for m in sorted(p, reverse=True)]
    if not terms:
        return "0"
    return " + ".join(terms).replace("+ -", "- ")


def main():
    generators = [
        {(2, 0, 0): F(4), (1, 2, 0): F(1), (0, 0, 1): F(-1), (0, 0, 0): F(1, 4)},
        {(1, 0, 0): F(2), (0, 2, 1): F(1), (0, 0, 0): F(1, 2)},
        {(2, 0, 1): F(-1), (1, 0, 0): F(1, 2), (0, 2, 0): F(1)},
    ]
    basis = buchberger(generators)
    print("Basis (lex x > y > z):")
    for p in basis:
        print(fmt_poly(p))
    univariate_z = [p for p in basis if all(m[0] == 0 and m[1] == 0 for m in p)]
    if len(univariate_z) != 1:
        raise SystemExit(f"expected one univariate-in-z basis element, found {len(univariate_z)}")
    paper_polynomial = univariate_z[0]
    print("Paper Example 1 displayed first polynomial:")
    print(fmt_poly(paper_polynomial))
    value = paper_polynomial.get((0, 0, 7), F(0))
    print(f"VALUE Leading coefficient of first basis polynomial {value}")


if __name__ == "__main__":
    main()
