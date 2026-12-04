# Original artifact attempt

Command: `bash reports/gillespie2014-powerlaw-moby-xmin/recipe.sh` (recipe commit pending). It invoked only `tools/sandbox.sh` for the network fetch, package installation and R execution. The CRAN archive SHA-256 matched the registered `4e9018b69b0cc012d29fe952959e39e08c2c99c7f4dde245e762131c809d440f`.

The first toolchain setup scope used `SANDBOX_WALL_SECONDS=60` and was terminated before the conda transaction completed; no paper code had run. That failed setup was bounded and recovered by repeating the dependency installation with a 180-second setup cap. The completed environment used R 4.5.3, VGAM 1.1_14 and the exact conda package URLs preserved in `conda-lock.txt` (SHA-256 recorded separately). The authors' unmodified poweRlaw 0.20.5 package then installed successfully.

The recipe ran the artifact's documented example call: `library(poweRlaw); data("moby"); m_pl <- displ$new(moby); est <- estimate_xmin(m_pl)`. The default observed-cutoff search completed inside its 30-second wall cap (at most 60 CPU seconds), returning `xmin=7`, `KS=0.0082526339538436799` and fitted exponent `1.952728`. The registered paper value is 0.008253; the absolute difference is approximately `3.66046e-7`, below the fixed `5e-7` tolerance. No claim or tolerance was edited.

Full command output and environment creation output: `recipe-run.log`. The initially attempted 60-second setup scope ended with `Terminated` while micromamba was downloading packages; the paper fit was not started in that attempt. Scratch is retained until the result and replay are committed.
