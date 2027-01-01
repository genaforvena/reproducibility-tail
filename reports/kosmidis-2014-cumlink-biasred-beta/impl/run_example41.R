# Example 4.1 (Kosmidis 2014, Table 4.1 / Section 4): two representations of the same counts.
# Counts are copied from the arXiv source (brclm.tex, Table "samedata"). x = -1/2 and x = 1/2.
args <- commandArgs(trailingOnly = TRUE)
src <- if (length(args) > 0) args[1] else "."
source(file.path(src, "rbcumlink.R"))

repA <- list(list(x = -0.5, y = c(8, 6, 1, 0)),
             list(x =  0.5, y = c(10, 0, 1, 0)),
             list(x =  0.5, y = c(8, 1, 0, 0)))
repB <- list(list(x = -0.5, y = c(8, 6, 1, 0)),
             list(x =  0.5, y = c(18, 1, 1, 0)))

# Ordinary ML: the slope is finite, alpha_3 diverges (paper: alpha_3 = +Inf).
ml <- optim(c(0, 1, 2.5, 0), function(d) -loglik(d, repB), method = "BFGS",
            control = list(maxit = 5000, reltol = 1e-14))
cat(sprintf("CHECK ML_slope_repB %.6f (paper -1.944)  ML_value_loglik %.6f\n", ml$par[4], -ml$value))

# Reduced-bias estimate from several starts; all must agree.
starts <- list(c(0, 1, 2.5, 0), c(-1, 0, 2, -1), c(1, 2, 3, 0.5))
rb_list <- lapply(starts, function(s) newton_root(function(d) score(d, repB, TRUE), s))
for (i in seq_along(rb_list)) {
  cat(sprintf("CHECK start%d iterations %d residual_max %.3e slope %.8f\n", i, rb_list[[i]]$iterations,
              max(abs(rb_list[[i]]$residual)), rb_list[[i]]$par[4]))
}
rbB <- rb_list[[1]]
rbA <- newton_root(function(d) score(d, repA, TRUE), rb_list[[1]]$par)
cat(sprintf("CHECK representationA_slope %.8f  representationB_slope %.8f\n", rbA$par[4], rbB$par[4]))
cat(sprintf("CHECK RB_alpha %.6f %.6f %.6f\n", rbB$par[1], rbB$par[2], rbB$par[3]))
cat(sprintf("CHECK RB_se_slope %.6f (paper 0.850)\n", se(rbB$par, repB)[4]))
cat(sprintf("VALUE bias_reduced_po_beta %.8f\n", rbB$par[4]))
