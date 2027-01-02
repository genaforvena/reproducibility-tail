#!/usr/bin/env python3
"""Reimplementation of the bound-state eigenvalue K of the scaled charged-hard-wall
Schrodinger-Poisson model, written from the method text of Berland (2010),
arXiv:1011.1896, section after Eq. (3). Stdlib only (runs in the sandbox with /usr/bin/python3).

Model (paper, Eq. 3 and the text after it):
    [-d^2/dx^2 + U(x)] phi(x) = K phi(x),   phi normalised, int |phi|^2 dx = 1
    U(x) = x - int_0^x (x - x') |phi(x')|^2 dx' - <x>,   <x> = int x |phi|^2 dx
    K = lowest eigenvalue; kappa = sqrt(-K) (K < 0, single bound state)
Discretisation (paper: uniform grid, finite differences, banded eigensolver):
    x_i = i*dx, i = 0..N, L = N*dx (cell length), dx = 1/inv.
    phi(0) = 0 (wave function vanishes at x = 0).
    Asymptotic boundary condition at the right edge, as written in the paper:
    phi(L + dx) = exp(-kappa*dx) phi(L). This folds into the last diagonal entry.
Interpretation choices (not stated in the paper, recorded in the report):
    - sqrt(K) in the paper's boundary condition is read as sqrt(-K) = kappa (K < 0).
    - Self-consistency is done by simple linear mixing of the normalised wave function,
      iterated to convergence; the fixed point does not depend on the mixing factor.
    - Tail of the density beyond L is included analytically in the normalisation and in
      <x> (rho_N * exp decay), so the result does not depend on an arbitrary cut.

Usage: python3 hardwall_scf.py INV [L]      (dx = 1/INV, default L = 50)
Prints diagnostics and a final line "VALUE K, bound-state eigenvalue ... <number>".
"""
import math
import sys


def thomas_solve(diag, off, rhs):
    """Solve a symmetric tridiagonal system with constant off-diagonal `off`."""
    n = len(diag)
    cp = [0.0] * n
    dp = [0.0] * n
    d0 = diag[0] if diag[0] != 0.0 else 1e-300
    cp[0] = off / d0
    dp[0] = rhs[0] / d0
    for i in range(1, n):
        m = diag[i] - off * cp[i - 1]
        if m == 0.0:
            m = 1e-300
        cp[i] = off / m
        dp[i] = (rhs[i] - off * dp[i - 1]) / m
    x = [0.0] * n
    x[n - 1] = dp[n - 1]
    for i in range(n - 2, -1, -1):
        x[i] = dp[i] - cp[i] * x[i + 1]
    return x


def apply_h(diag, off, v):
    n = len(v)
    out = [0.0] * n
    for i in range(n):
        s = diag[i] * v[i]
        if i > 0:
            s += off * v[i - 1]
        if i < n - 1:
            s += off * v[i + 1]
        out[i] = s
    return out


def dot(u, v):
    return sum(a * b for a, b in zip(u, v))


def count_below(diag, off, s):
    """Number of eigenvalues of the tridiagonal matrix strictly below s (Sturm count)."""
    count = 0
    p = 0.0
    for i, d in enumerate(diag):
        if i == 0:
            p = d - s
        else:
            if p == 0.0:
                p = 1e-300
            p = (d - s) - off * off / p
        if p < 0.0:
            count += 1
    return count


def lowest_eig_bisect(diag, off):
    """Lowest eigenpair: Sturm bisection for the value, then inverse iteration just below it."""
    lo = min(diag) - 2.0 * abs(off)
    hi = max(diag) + 2.0 * abs(off)
    if count_below(diag, off, hi) < 1:
        raise ValueError("Gershgorin upper bound has no eigenvalue below it (bug)")
    for _ in range(200):
        mid = 0.5 * (lo + hi)
        if count_below(diag, off, mid) >= 1:
            hi = mid
        else:
            lo = mid
        if hi - lo <= 1e-15 * max(1.0, abs(hi)):
            break
    lam = hi
    sigma = lam - 1e-9 * max(1.0, abs(lam))
    shifted = [d - sigma for d in diag]
    v = [1.0] * len(diag)
    for _ in range(4):
        y = thomas_solve(shifted, off, v)
        ny = math.sqrt(dot(y, y))
        v = [c / ny for c in y]
    return lowest_eig(diag, off, v)


def lowest_eig(diag, off, v0, max_rqi=12):
    """Rayleigh quotient iteration from v0; converges to the eigenpair nearest the start."""
    n = len(v0)
    norm = math.sqrt(dot(v0, v0))
    v = [c / norm for c in v0]
    sigma = dot(v, apply_h(diag, off, v))
    for _ in range(max_rqi):
        shifted = [d - sigma for d in diag]
        y = thomas_solve(shifted, off, v)
        ny = math.sqrt(dot(y, y))
        v = [c / ny for c in y]
        new_sigma = dot(v, apply_h(diag, off, v))
        if abs(new_sigma - sigma) < 1e-15 * max(1.0, abs(sigma)):
            sigma = new_sigma
            break
        sigma = new_sigma
    return sigma, v


def main():
    inv = int(sys.argv[1]) if len(sys.argv) > 1 else 100
    L = float(sys.argv[2]) if len(sys.argv) > 2 else 50.0
    dx = 1.0 / inv
    N = int(round(L * inv))           # unknowns phi_1..phi_N; phi_0 = 0
    a = 1.0 / (dx * dx)
    off = -a
    x = [i * dx for i in range(N + 1)]

    # initial guess: x exp(-x) shape, physically normalised
    phi = [0.0] * (N + 1)
    for i in range(1, N + 1):
        phi[i] = x[i] * math.exp(-x[i])

    def physical_norm(ph, kappa):
        rho = [p * p for p in ph]
        s = dx * (sum(rho[1:N]) + 0.5 * rho[N]) + rho[N] / (2.0 * kappa)
        return [p / math.sqrt(s) for p in ph]

    K = -0.25
    kappa = math.sqrt(-K)
    phi = physical_norm(phi, kappa)
    alpha = 0.3
    vec = phi[1:]
    max_iter = 4000
    converged = False
    for it in range(1, max_iter + 1):
        rho = [p * p for p in phi]
        # cumulative integrals from 0 to x_i (trapezoid), rho_0 = 0
        I0 = [0.0] * (N + 1)
        I1 = [0.0] * (N + 1)
        for i in range(1, N + 1):
            I0[i] = I0[i - 1] + 0.5 * dx * (rho[i - 1] + rho[i])
            I1[i] = I1[i - 1] + 0.5 * dx * (x[i - 1] * rho[i - 1] + x[i] * rho[i])
        tail_x = rho[N] * (L / (2.0 * kappa) + 1.0 / (4.0 * kappa * kappa))
        xbar = I1[N] + tail_x
        U = [x[i] - (x[i] * I0[i] - I1[i]) - xbar for i in range(N + 1)]

        diag = [2.0 * a + U[i] for i in range(1, N + 1)]
        diag[N - 1] = 2.0 * a - a * math.exp(-kappa * dx) + U[N]
        # Rayleigh-quotient iteration from the current wave function
        if it == 1:
            Knew, vnew = lowest_eig_bisect(diag, off)
        else:
            Knew, vnew = lowest_eig(diag, off, vec)
        # ground state: no sign change
        nodes = sum(1 for i in range(len(vnew) - 1) if vnew[i] * vnew[i + 1] < 0)
        if nodes != 0:
            print("FAILED: node count %d, not the ground state" % nodes)
            sys.exit(3)
        if dot(vnew, vec) < 0:
            vnew = [-c for c in vnew]
        # early iterations may not yet bind; the decay constant is floored and K is
        # checked to be negative at convergence (see the final check below)
        knew_kappa = math.sqrt(max(-Knew, 0.01))
        phinew = [0.0] + vnew
        phinew = physical_norm(phinew, knew_kappa)
        mixed = [(1 - alpha) * p + alpha * q for p, q in zip(phi, phinew)]
        mixed = physical_norm(mixed, knew_kappa)
        dK = abs(Knew - K)
        dphi = max(abs(p - q) for p, q in zip(mixed, phi))
        K = Knew
        kappa = knew_kappa
        phi = mixed
        vec = phi[1:]
        if it % 50 == 0 or (dK < 1e-13 and dphi < 1e-11):
            print("iter %d K=%.12f dK=%.3e dphi=%.3e <x>=%.10f" % (it, K, dK, dphi, xbar))
        if dK < 1e-13 and dphi < 1e-11:
            converged = True
            break
    if not converged:
        print("FAILED: no convergence after %d iterations (last dK=%.3e)" % (max_iter, dK))
        sys.exit(5)
    if K >= 0:
        print("FAILED: converged K = %r is not a bound state" % K)
        sys.exit(4)
    print("converged at iter %d" % it)
    print("inv=%d dx=%r N=%d L=%g" % (inv, dx, N, L))
    print("K=%.10f kappa=%.10f <x>=%.10f U0=%.10f" % (K, kappa, xbar, U[0]))
    print("VALUE K, bound-state eigenvalue of the scaled model (Table II) %.10f" % K)


if __name__ == "__main__":
    main()
