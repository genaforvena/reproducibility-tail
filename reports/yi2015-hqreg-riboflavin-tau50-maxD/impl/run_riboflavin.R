# Table 1 riboflavin, tau = 0.50: max over the 100 hqreg lambdas of D(lambda) = (fQ(hqreg) - fQ(quantreg)) / fQ(quantreg).
# Written from the paper's text (arXiv:1509.02957 v2, Sec. 5.1, eq. 3.1, Table 1):
#  - fQ(beta0, beta) = (1/n) sum rho_tau(y - beta0 - x'beta) + lambda * P_alpha(beta), alpha = 1 (lasso), intercept not penalised.
#  - lambda grid: the 100 values of the hqreg solution path (hqreg default sequence; the paper says "a solution path along 100 lambda values using hqreg").
#  - quantreg 5.24, called for each lambda with 2*n*lambda (paper: "we equivalently supplied quantreg with 2n lambda").
#  - hqreg with preprocess = "none" on already standardized data; data standardized beforehand (unstated detail: here X and y both scaled, n-1 sd).
#  - Riboflavin: the 1000 features with largest variance (computed on the raw features, unstated detail).
# Prints VALUE lines for the G5 replay.
args <- commandArgs(trailingOnly = TRUE)
lib_qr <- "/work/lib-qr524"
lib_hq <- "/work/lib-patched"
.libPaths(c(lib_qr, lib_hq, .libPaths()))
suppressMessages({ library(quantreg); library(hqreg) })
cat("R", R.version.string, "\n")
cat("quantreg", as.character(packageVersion("quantreg")), " hqreg", as.character(packageVersion("hqreg")), "\n")

e <- new.env()
load("/work/hdi/hdi/data/riboflavin.RData", envir = e)
cat("objects:", ls(e), "\n")
obj <- get(ls(e)[1], envir = e)
if (is.list(obj) && all(c("x", "y") %in% names(obj))) { X0 <- as.matrix(obj$x); y0 <- as.numeric(obj$y) } else {
  stop("unexpected riboflavin structure")
}
cat("raw dims:", dim(X0), " length(y)=", length(y0), "\n")
v <- apply(X0, 2, var)
keep <- order(v, decreasing = TRUE)[1:1000]
X <- scale(X0[, keep])
y <- as.numeric(scale(y0))
n <- nrow(X)
cat("n =", n, " p =", ncol(X), "\n")

tau <- 0.5
rho <- function(u, tau) u * (tau - (u < 0))
fQ <- function(b0, b, lam) {
  r <- y - b0 - as.numeric(X %*% b)
  mean(rho(r, tau)) + lam * sum(abs(b))
}

t0 <- proc.time()
fit <- hqreg(X, y, method = "quantile", tau = tau, alpha = 1, preprocess = "none", nlambda = 100)
cat("hqreg time (s):", round((proc.time() - t0)[3], 1), "\n")
lams <- fit$lambda
cat("lambda count:", length(lams), " range:", signif(range(lams), 4), "\n")

Dvals <- numeric(length(lams))
B <- as.matrix(fit$beta)
cat("beta dims:", dim(B), "\n")
t1 <- proc.time()
for (k in seq_along(lams)) {
  lam <- lams[k]
  if (nrow(B) == ncol(X) + 1) { b0h <- B[1, k]; bh <- B[-1, k] } else { bh <- B[, k]; b0h <- fit$b0[k] }
  rq_fit <- rq.fit.lasso(cbind(1, X), y, tau = tau, lambda = 2 * n * lam)
  bq <- rq_fit$coefficients
  b0q <- bq[1]; bqq <- bq[-1]
  fh <- fQ(b0h, bh, lam)
  fq <- fQ(b0q, bqq, lam)
  Dvals[k] <- (fh - fq) / fq
  if (k %% 10 == 0) cat("lambda", k, "done (s):", round((proc.time() - t1)[3], 1), " D=", signif(Dvals[k], 4), "\n")
}
cat("quantreg loop time (s):", round((proc.time() - t1)[3], 1), "\n")
cat("min D:", signif(min(Dvals), 6), " max D:", signif(max(Dvals), 6), "\n")
cat("paper Table 1 riboflavin tau=0.50: min -3.6e-10, max 2.0e-2\n")
cat(sprintf("VALUE riboflavin_tau050_maxD %.8g\n", max(Dvals)))
