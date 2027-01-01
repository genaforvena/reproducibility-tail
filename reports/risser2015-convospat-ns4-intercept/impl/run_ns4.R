# NS4 fit of convoSPAT 1.1.1 on USprecip97 (Risser & Calder 2015, Table 3 row NS4, Table 4 column NS4).
# Settings as stated in the paper (v4 text, Section 5.1 / Section 7): mean model with longitude and
# latitude main effects plus intercept; coarse grid K=15 mixture components; lambda_w = 6.0; fit radius 3.9;
# exponential correlation; spatially varying nugget and variance (NS4 = SV anisotropy, variance, nugget).
# Not verified against paper text: the exact mean-model formula and the coordinate scaling (see result.md).
library(convoSPAT)
data("USprecip97", package = "convoSPAT")  # LazyData dataset shipped in the package
str(USprecip97)
dat <- data.frame(USprecip97)
names(dat) <- tolower(names(dat))
lon <- dat$longitude
lat <- dat$latitude
y <- dat$log.annual.ppt
coords <- cbind(lon, lat)
t0 <- Sys.time()
fit <- NSconvo_fit(coords = coords, data = y, cov.model = "exponential",
                   mean.model = y ~ lon + lat,
                   N.mc = 15, lambda.w = 6.0, fit.radius = 3.9,
                   ns.nugget = TRUE, ns.variance = TRUE)
cat("elapsed_min", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 3), "\n")
print(fit$Mean.coefs)
b0 <- fit$Mean.coefs[1, 1]
cat(sprintf("VALUE ns4_beta0_intercept %.6f\n", b0))
