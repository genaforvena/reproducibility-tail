# Timing probe: one rq.fit.lasso call at lambda_1 and lambda_100 (same setup as run_riboflavin.R).
.libPaths(c("/work/lib-qr524", "/work/lib-patched", .libPaths()))
suppressMessages({ library(quantreg); library(hqreg) })
cat("quantreg", as.character(packageVersion("quantreg")), " hqreg", as.character(packageVersion("hqreg")), "\n")
e <- new.env(); load("/work/hdi/hdi/data/riboflavin.RData", envir = e)
obj <- get(ls(e)[1], envir = e)
X0 <- as.matrix(obj$x); y0 <- as.numeric(obj$y)
keep <- order(apply(X0, 2, var), decreasing = TRUE)[1:1000]
X <- scale(X0[, keep]); y <- as.numeric(scale(y0)); n <- nrow(X)
fit <- hqreg(X, y, method = "quantile", tau = 0.5, alpha = 1, preprocess = "none", nlambda = 100)
lams <- fit$lambda
for (k in c(1, 100)) {
  t0 <- proc.time()
  r <- rq.fit.lasso(cbind(1, X), y, tau = 0.5, lambda = 2 * n * lams[k])
  cat(sprintf("lambda_%d = %.5f  elapsed_s = %.2f  iterations-coef-len = %d\n", k, lams[k], (proc.time() - t0)[3], length(r$coefficients)))
}
