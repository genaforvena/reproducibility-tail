# Reimplementation (CC0), written from the paper's text only:
# Kosmidis (2014), "Improved estimation in cumulative link models", JRSS-B 76(1).
#   Model (Section 5, cumulative logit with one slope):  logit P(Y <= s | x_r) = alpha_s - beta * x_r, s = 1..q,
#   k = q + 1 categories, G = logistic. delta = (alpha_1..alpha_q, beta).
#   Score and Fisher information: standard multinomial/GLM forms with D_r = m_r J_r (Section 4.1).
#   Adjusted score: eq. (adjustedScore2) with c_rs from eq. (add.adj): c_rs = 1/2 m_r g'_rs v_rss,
#   c_r0 = c_rk = 0, v_rss = s-th diagonal of V_r = Z_r F^{-1} Z_r^T (Section 4.1, eq. (adjustment) and (adjustment2)).
#   g = G' (density), g' = G'' (Section 4.1). The reduced-bias estimate solves U*(delta) = 0 (eq. adjusted.score).
# The registered claim is the slope estimate -1.761 of Example 4.1 (Section 4, lines 825-829).

G  <- function(eta) plogis(eta)
g  <- function(eta) dlogis(eta)
gp <- function(eta) dlogis(eta) * (1 - 2 * plogis(eta))

# Row-level quantities for one covariate value x with category counts y (length k = q + 1).
row_parts <- function(delta, x, y) {
  k <- length(y); q <- k - 1L
  eta <- delta[1:q] - delta[q + 1L] * x
  pi  <- diff(c(0, G(eta), 1))                      # pi_1..pi_k
  gs  <- g(eta); gps <- gp(eta)
  J <- matrix(0, q, q)                               # J[u,s] = d pi_u / d eta_s / g_s pattern (categories 1..q)
  for (s in 1:q) {
    J[s, s] <- gs[s]
    if (s < q) J[s + 1, s] <- -gs[s]
  }
  Z <- cbind(diag(q), rep(-x, q))                    # d eta_r / d delta (q x (q+1))
  S0 <- diag(pi[1:q], q) - pi[1:q] %*% t(pi[1:q])    # incomplete multinomial covariance per unit count
  list(q = q, k = k, y = y, m = sum(y), pi = pi, gs = gs, gps = gps, J = J, Z = Z, S0 = S0)
}

# Fisher information for delta, summed over rows (F = sum_r Z_r' (m_r J' S0^-1 J) Z_r).
fisher <- function(delta, data) {
  p <- length(delta)
  F <- matrix(0, p, p)
  for (d in data) {
    rp <- row_parts(delta, d$x, d$y)
    Fr <- rp$m * t(rp$J) %*% solve(rp$S0) %*% rp$J
    F <- F + t(rp$Z) %*% Fr %*% rp$Z
  }
  F
}

# Ordinary score (adjust = FALSE) or bias-reducing adjusted score (adjust = TRUE), eq. (adjustedScore2).
score <- function(delta, data, adjust = TRUE) {
  p <- length(delta)
  Finv <- if (adjust) solve(fisher(delta, data)) else NULL
  U <- numeric(p)
  for (d in data) {
    rp <- row_parts(delta, d$x, d$y)
    q <- rp$q; k <- rp$k; y <- rp$y; pi <- rp$pi; gs <- rp$gs
    cs <- numeric(q)
    if (adjust) {
      V <- rp$Z %*% Finv %*% t(rp$Z)                 # V_r = Z_r F^-1 Z_r'
      cs <- 0.5 * rp$m * rp$gps * diag(V)[1:q]       # c_rs = 1/2 m_r g'_rs v_rss  (s = 1..q)
    }
    cc <- c(0, cs, 0)                                # cc[s + 1] = c_s, with c_0 = c_k = 0
    for (s in 1:q) {
      term <- gs[s] * ((y[s] + cc[s + 1] - cc[s]) / pi[s] -
                       (y[s + 1] + cc[s + 2] - cc[s + 1]) / pi[s + 1])
      U <- U + term * rp$Z[s, ]
    }
  }
  U
}

# Newton iteration on a root-finding function with a central-difference Jacobian.
newton_root <- function(f, start, tol = 1e-12, maxit = 200) {
  d <- start
  for (it in seq_len(maxit)) {
    fd <- f(d)
    if (max(abs(fd)) < tol) break
    h <- 1e-6 * pmax(1, abs(d))
    Jm <- sapply(seq_along(d), function(j) {
      e <- numeric(length(d)); e[j] <- h[j]
      (f(d + e) - f(d - e)) / (2 * h[j])
    })
    d <- d - solve(Jm, fd)
  }
  list(par = d, residual = f(d), iterations = it)
}

loglik <- function(delta, data) {
  s <- 0
  for (d in data) {
    rp <- row_parts(delta, d$x, d$y)
    nz <- d$y > 0                                    # 0 * log(0) is taken as 0 (cells with zero counts)
    s <- s + sum(d$y[nz] * log(rp$pi[nz]))
  }
  s
}

# Standard errors from the inverse Fisher information at delta.
se <- function(delta, data) sqrt(diag(solve(fisher(delta, data))))
