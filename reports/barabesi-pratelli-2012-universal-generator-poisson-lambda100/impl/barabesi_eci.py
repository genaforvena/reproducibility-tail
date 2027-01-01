# Reimplementation (written from Barabesi & Pratelli 2012, arXiv:1211.0815v1, Section 2 and Section 3).
# Expected number of proposal iterations E_tau of the universal rejection generator for an integer-valued
# X with characteristic function psi(t) = E[exp(itX)], at the mean-centring tau = round(lambda).
#
# Paper definitions used (Result 1, inequality (2)-(3), Result 2):
#   rho   = (1/pi) * int_0^pi |psi_X(t)| dt                  (bound from g = 1)
#   sigma = (1/pi) * int_0^pi |E[(X-tau)^2 exp(it X)]| dt    (bound from g = (x-tau)^2)
#   sig~  = Round(sqrt(sigma/rho)) + 1/2                     (Result 2, sigma-tilde; a width, so a square root)
#   E_tau = 2 * (sig~ * rho + sigma / sig~)                  (Result 2, E_tau)
# The integration range is [0, pi], not [0, inf): X is integer-valued, so psi_X is 2*pi-periodic and the
# inversion formula integrates over one period (the paper's "finite range" remark, Section 2).
#
# Poisson: psi_X(t) = exp(lam (e^{it} - 1)), and E[(X-tau)^2 e^{itX}] = G(s) (lam^2 s^2 + lam s (1 - 2 tau) + tau^2)
# with s = e^{it}, G(s) = exp(lam (s - 1)); modulus |G| = exp(lam (cos t - 1)).
# Usage: python3 -I barabesi_eci.py N   (composite Simpson with N panels on [0, pi])
import math, sys

def simpson(f, a, b, n):
    if n % 2: n += 1
    h = (b - a) / n
    s = f(a) + f(b)
    for i in range(1, n):
        s += (4 if i % 2 else 2) * f(a + i * h)
    return s * h / 3.0

def expected_proposals(lam, tau, n):
    G = lambda t: math.exp(lam * (math.cos(t) - 1.0))
    rho = simpson(lambda t: G(t), 0.0, math.pi, n) / math.pi
    def d2(t):
        s = complex(math.cos(t), math.sin(t))
        return abs(math.exp(lam * (math.cos(t) - 1.0)) * (lam * lam * s * s + lam * s * (1 - 2 * tau) + tau * tau))
    sigma = simpson(d2, 0.0, math.pi, n) / math.pi
    sig_t = round(math.sqrt(sigma / rho)) + 0.5
    E = 2.0 * (sig_t * rho + sigma / sig_t)
    return E, rho, sigma, sig_t

if __name__ == "__main__":
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 200000
    # Sanity: Table I row E_tau* for Poisson (paper values): lam -> paper E
    table = {1: 1.99, 2: 1.83, 5: 1.66, 10: 1.61, 20: 1.59, 50: 1.58, 100: 1.58}
    for lam, paper in table.items():
        tau = round(lam)
        E, rho, sigma, st = expected_proposals(float(lam), tau, n)
        print(f"CHECK lam={lam} tau={tau} E={E:.6f} paper_table={paper} rho={rho:.9f} sigma={sigma:.9f} sig_tilde={st}")
    E, rho, sigma, st = expected_proposals(100.0, 100, n)
    print(f"RESULT lam=100 tau=100 E={E:.10f} rho={rho:.10f} sigma={sigma:.10f} sig_tilde={st} panels={n}")
    print(f"VALUE poisson_lambda_100_expected_proposals {E:.10f}")
