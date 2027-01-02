# Lasso fit at the Cp-selected tuning parameter, diabetes data (lars 1.3 copy: n=442, p=10), msgps 1.3.5.
# msgps convention: penalty="enet" with alpha=0 is the lasso (the package rejects alpha=1).
# tau2 = unbiased error-variance estimate of the most complex (full OLS) model, sum(res^2)/(n-p-1),
# as the paper's Section 2 text prescribes (paper line "the unbiased estimator of error variance of the most complex model").
# Prints one VALUE line per coefficient of the Cp column (the registered claim's 11 numbers).
library(msgps); library(lars)
data(diabetes)
X <- as.matrix(diabetes$x); y <- as.numeric(diabetes$y)
n <- nrow(X); p <- ncol(X)
ols <- lm(y ~ X)
tau2 <- sum(residuals(ols)^2) / (n - p - 1)
cat(sprintf("msgps %s, lars %s, tau2 = %.6f\n", as.character(packageVersion("msgps")), as.character(packageVersion("lars")), tau2))
fit <- msgps(X, y, penalty = "enet", alpha = 0, tau2 = tau2, stand.coef = FALSE)
b <- coef(fit, criterion = "Cp")
print(b)
nm <- c("intercept", "age", "sex", "bmi", "map", "tc", "ldl", "hdl", "tch", "ltg", "glu")
for (i in seq_along(nm)) cat(sprintf("VALUE lasso_cp_table7_%s %.6f\n", nm[i], b[i, "Cp"]))
