# Section 1.5.1 of Caimo & Gollini (2015), with only the unavailable data
# loading step replaced by a conversion of the same canonical Lusseau network.
suppressPackageStartupMessages(library(Bergm))

edges <- read.table("/work/dolphins-edges.tsv", header = FALSE)
y <- network::network(edges, matrix.type = "edgelist", directed = FALSE)
model <- y ~ edges +
  gwnsp(.6, fixed = TRUE) +
  gwesp(.6, fixed = TRUE)

set.seed(1)
post <- bergm(
  model,
  main.iters = as.integer(Sys.getenv("MAIN_ITERS", "1200")),
  aux.iters = as.integer(Sys.getenv("AUX_ITERS", "3000")),
  nchains = 9
)

# bergm.output reports this exact per-chain statistic; emitting it in the
# replay protocol avoids graphics and keeps the recipe machine-readable.
chain1_edges_mean <- mean(post$Theta[, 1, 1])
cat("VALUE dolphins_chain1_edges_mean_seed_1", format(chain1_edges_mean, digits = 17), "\n")
