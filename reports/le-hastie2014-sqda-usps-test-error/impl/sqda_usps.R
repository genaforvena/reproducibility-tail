# Reimplementation from Le & Hastie (2014), Section 2, equations (1) and (5),
# and the USPS example on paper pages 3-4. The paper does not specify the
# five-fold assignment or a finite lambda grid; this implementation fixes seed
# 1 (the registered seed), stratifies folds, and scans 101 evenly spaced lambdas
# from zero to the group-lasso threshold. No test-set value is used in tuning.
suppressPackageStartupMessages(library(JGL))
suppressPackageStartupMessages(library(ElemStatLearn))

data(zip.train, package = "ElemStatLearn")
data(zip.test, package = "ElemStatLearn")

make_x <- function(dat) {
  raw <- dat[dat[, 1] %in% c(3, 8), , drop = FALSE]
  y <- ifelse(raw[, 1] == 3, 1L, 2L)
  px <- raw[, -1, drop = FALSE]
  out <- matrix(0, nrow(px), 64)
  for (r in 0:7) for (c in 0:7) {
    ix <- c((2*r)*16 + 2*c + 1, (2*r)*16 + 2*c + 2,
            (2*r+1)*16 + 2*c + 1, (2*r+1)*16 + 2*c + 2)
    out[, r*8 + c + 1] <- rowMeans(px[, ix, drop = FALSE])
  }
  list(x = out, y = y)
}

train <- make_x(zip.train)
test <- make_x(zip.test)
stopifnot(sum(train$y == 1L) == 658L, sum(train$y == 2L) == 542L,
          sum(test$y == 1L) == 166L, sum(test$y == 2L) == 166L)

folds <- integer(length(train$y))
seed <- as.integer(Sys.getenv("SQDA_SEED", "1"))
set.seed(seed)
for (g in 1:2) {
  ix <- which(train$y == g)
  folds[ix] <- sample(rep(1:5, length.out = length(ix)))
}

lambda_max <- function(x, y) {
  ns <- vapply(1:2, function(g) sum(y == g), integer(1))
  ss <- lapply(1:2, function(g) {
    z <- x[y == g, , drop = FALSE]
    z <- sweep(z, 2, colMeans(z), "-")
    crossprod(z) / nrow(z)
  })
  p <- ncol(x)
  max(vapply(which(lower.tri(ss[[1]])), function(k) {
    ij <- arrayInd(k, c(p, p))
    sqrt(sum((ns * vapply(1:2, function(g) ss[[g]][ij[1], ij[2]], numeric(1)))^2))
  }, numeric(1)))
}

fit_theta <- function(x, y, lambda) {
  groups <- lapply(1:2, function(g) x[y == g, , drop = FALSE])
  ans <- JGL(Y = groups, penalty = "group", lambda1 = 0, lambda2 = lambda,
             weights = "sample.size", penalize.diagonal = FALSE,
             return.whole.theta = TRUE, maxiter = 500, tol = 1e-5)
  ans$theta
}

predict_sqda <- function(theta, xtrain, ytrain, xnew) {
  mu <- lapply(1:2, function(g) colMeans(xtrain[ytrain == g, , drop = FALSE]))
  pri <- vapply(1:2, function(g) mean(ytrain == g), numeric(1))
  score <- sapply(1:2, function(g) {
    th <- theta[[g]]
    centered <- sweep(xnew, 2, mu[[g]], "-")
    0.5 * as.numeric(determinant(th, logarithm = TRUE)$modulus) -
      0.5 * rowSums((centered %*% th) * centered) + log(pri[g])
  })
  max.col(score, ties.method = "first")
}

lm <- lambda_max(train$x, train$y)
grid <- seq(0, lm, length.out = 101)
cv_error <- numeric(length(grid))
for (j in seq_along(grid)) {
  wrong <- 0L
  for (f in 1:5) {
    fit <- folds != f
    val <- !fit
    theta <- fit_theta(train$x[fit, , drop = FALSE], train$y[fit], grid[j])
    pred <- predict_sqda(theta, train$x[fit, , drop = FALSE], train$y[fit],
                         train$x[val, , drop = FALSE])
    wrong <- wrong + sum(pred != train$y[val])
  }
  cv_error[j] <- wrong / length(train$y)
}
best <- which.min(cv_error)
theta <- fit_theta(train$x, train$y, grid[best])
pred <- predict_sqda(theta, train$x, train$y, test$x)
err <- mean(pred != test$y)
cat(sprintf("CV seed=%d folds=stratified-5 lambda=%.12g cv_error=%.12g\n", seed, grid[best], cv_error[best]))
cat(sprintf("TEST misclassified=%d total=%d\n", sum(pred != test$y), length(test$y)))
cat(sprintf("VALUE SQDA USPS test error %.12g\n", err))
