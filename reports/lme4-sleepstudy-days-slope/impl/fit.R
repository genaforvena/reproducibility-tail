# Fit the fm1 model from Bates et al. (arXiv:1406.5823v1, Sec. 1.2-1.3) on the sleepstudy data
# shipped with lme4 1.1-7, and print the fixed-effect Days slope (ms/day) and intercept.
suppressMessages(library(lme4, lib.loc = "/work/rlib"))
cat("lme4", as.character(packageVersion("lme4", lib.loc = "/work/rlib")), "R", R.version.string, "\n")
fm1 <- lmer(Reaction ~ Days + (Days | Subject), data = sleepstudy)
fe <- fixef(fm1)
cat(sprintf("VALUE days_slope %.6f\n", fe[["Days"]]))
cat(sprintf("INFO intercept %.6f\n", fe[["(Intercept)"]]))
print(summary(fm1))
