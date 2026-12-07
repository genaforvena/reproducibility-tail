# Driver for the authors' supplementary implementation of Fop et al. (2017).
# The called functions remain unchanged in R_code/Functions/ from the publisher ZIP.
args <- commandArgs(trailingOnly = TRUE)
data_file <- args[[1]]

d <- read.table(data_file, header = TRUE)
complete <- complete.cases(d)
x <- d[complete, setdiff(names(d), "group"), drop = FALSE]
stopifnot(nrow(x) == 425L, ncol(x) == 36L)

source("Functions/varselLCA.R")
set.seed(1)
fit <- varselLCA(x, G = 1:7, swap1 = TRUE, swap2 = TRUE,
                 parallel = FALSE, trace = TRUE)

cat("COMPLETE_CASES", nrow(x), "\n")
cat("CRITERIA", ncol(x), "\n")
cat("SELECTED", paste(fit$variables, collapse = ","), "\n")
cat("SELECTED_G", fit$model$G, "\n")
for (g in names(fit$model$BIC)) cat("BIC", g, fit$model$BIC[[g]], "\n")
