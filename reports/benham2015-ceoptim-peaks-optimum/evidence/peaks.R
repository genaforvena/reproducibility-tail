require(CEoptim)
fun <- function(x){3*(1-x[1])^2*exp(-x[1]^2 - (x[2]+1)^2)-10*(x[1]/5 +
                    -x[1]^3 - x[2]^5)*exp(-x[1]^2 - x[2]^2) +
                    -1/3*exp(-(x[1]+1)^2 - x[2]^2)}
set.seed(1234) # as printed in the paper
mu0 <- c(-3,-3); sigma0 <- c(10,10)
res <- CEoptim(fun, maximize=TRUE, continuous=list(mean=mu0,sd=sigma0))
print(res)
cat(sprintf("VALUE peaks_maximum_seed_1234 %.6f\n", res$optimum))
