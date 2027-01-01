# Transcribed from arXiv 1105.3605v1, Section 4 ("To emulate [see Buhlmann and Yu, 2003]"),
# pp. 17-18. The printed code calls ibr(XXA, YA) (the 2011 matrix interface). The installed
# ibr 2.4-2 (CRAN, 2026-06-02) takes ibr(formula, data), so the call is ported to
#   ibr(y ~ . - 1, data = cbind(y = YA, XXA)) and predict(res, newdata = XXT).
# The original call failed: see evidence/original-attempt-ibr-XXA-YA.log. The RNG setting
# sample.kind = 'Rounding' is the registered caveat of the claim (queue/<id>.json).
args <- commandArgs(trailingOnly = TRUE)
samp <- if (length(args) >= 1) args[1] else "Rounding"
RNGkind(sample.kind = samp)
library(ibr, lib.loc = "/work/rlib")
data(ozone, package = "ibr")
cat("R:", R.version.string, "| ibr:", as.character(packageVersion("ibr", lib.loc = "/work/rlib")),
    "| mgcv:", as.character(packageVersion("mgcv")), "| sample.kind:", RNGkind()[3], "\n")
XX <- ozone[, -1]
Y <- ozone[, 1]
erreur1.5 <- rep(0, 33 * 50)
aa <- c(1, 945095059, 162152953)
for (i in 1:50) {
  set.seed(aa + i)
  ind <- sample(1:330, 33)
  XXA <- XX[-ind, ]
  YA <- Y[-ind]
  XXT <- XX[ind, ]
  YT <- Y[ind]
  res.ibr <- ibr(y ~ . - 1, data = cbind(y = YA, XXA))
  erreur1.5[(33 * (i - 1) + 1):(33 * i)] <- YT - predict(res.ibr, newdata = XXT)
}
value <- mean(erreur1.5^2)
cat(sprintf("MSE %.6f (n=%d residuals)\n", value, length(erreur1.5)))
cat(sprintf("VALUE pooled out-of-sample MSE of ibr on 50 random splits of ozone %.6f\n", value))
