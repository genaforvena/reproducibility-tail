# Monte Carlo driver for Ross et al. (2013), Section 5.2, Table 2.
# The authors' cpm package supplies the detector; the paper does not ship its table driver.
args <- commandArgs(trailingOnly = TRUE)
n <- if (length(args) >= 1) as.integer(args[[1]]) else 20000L
seed <- if (length(args) >= 2) as.integer(args[[2]]) else 1L
stopifnot(n > 0L)

suppressPackageStartupMessages(library(cpm))
set.seed(seed)
tau <- 300L
max_time <- 10000L
keep <- numeric(n)
pre_change_alarm <- 0L
censored <- 0L
for (i in seq_len(n)) {
  x <- c(rbinom(tau - 1L, 1L, 0.1), rbinom(max_time - tau + 1L, 1L, 0.2))
  z <- detectChangePoint(x, cpmType = "FET", ARL0 = 500, startup = 20, lambda = 0.1)
  t <- z$detectionTime
  if (t > tau) {
    keep[[i]] <- t - tau
  } else if (t > 0L) {
    pre_change_alarm <- pre_change_alarm + 1L
  } else {
    censored <- censored + 1L
  }
}
selected <- keep[keep > 0]
if (censored > 0L) stop(sprintf("%d sequences had no alarm by t=%d; estimate is censored", censored, max_time))
if (length(selected) == 0L) stop("no post-change detections")
write.table(data.frame(delay = keep), "/work/delays.tsv", sep = "\t", row.names = FALSE, quote = FALSE)
value <- mean(selected)
cat(sprintf("n=%d seed=%d post_change=%d pre_change_alarm=%d censored=%d\n", n, seed, length(selected), pre_change_alarm, censored))
cat(sprintf("VALUE FET CPM λ=0.1 delay θ0=0.1 to θ1=0.2 at τ=300 %.15g\n", value))
