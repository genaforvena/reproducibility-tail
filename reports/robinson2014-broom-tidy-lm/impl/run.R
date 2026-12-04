# Paper Section 2, Robinson.Rnw lines 61–72:
fit <- lm(mpg ~ wt + qsec, data = mtcars)
library(broom)
result <- tidy(fit)
print(result)
value <- result$estimate[result$term == "wt"]
stopifnot(length(value) == 1L)
cat("VALUE wt_coefficient_estimate", format(value, digits = 17, scientific = FALSE), "\n")
