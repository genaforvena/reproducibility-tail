# Lund et al. GLAM taxi objective benchmark

**Verdict: blocked.** The registered maximum relative objective deviation remains unknown (`ours = null`). I did not alter the claim or tolerance.

## Claim

Section 4.2.2, Figure 5: maximum relative objective deviation for the January 2013 Manhattan taxi benchmark, registered paper value `0.015`, absolute tolerance `0.005`. The benchmark covers 100 penalty values. No produced value is available for comparison.

## Original artifact and environment

The registered CRAN source archive `glamlasso_2.0.1.tar.gz` was fetched through `tools/sandbox.sh --fetch`; its SHA-256 matched the queue's `54d80bced01919be3dccfb19dd9a4e08d94928658b319c46a1098c9cc4b607f5`. The first sandbox attempt found no R (`R: command not found`). After installing micromamba 2.10.0 in the sandbox, I created an environment pinned in `evidence/environment-explicit.txt` (R 4.2.3, glmnet 4.1_8, Rcpp 1.0.12, RcppArmadillo 0.12.8.4.0, Matrix 1.6_5 and dependencies). The authors' package compiled and loaded successfully as glamlasso 2.0.1; see `evidence/original-package-install.log`. This did not execute the benchmark.

The arXiv paper says the benchmark scripts and data are in `SuppMatJCGS.zip`. Both direct requests to the paper's Taylor & Francis supplement endpoint returned HTTP 403. The paper's taxi-data page links to an all-year Internet Archive trip archive whose metadata size is 4,102,781,969 bytes. That exceeds the sandbox's 2 GiB per-file write limit; the current environment already uses 1.8 GiB of the 5 GiB per-run scratch allowance. The needed input is January pickups, but the cited page provides only the all-year archive, and I could not retrieve the supplement that contains the benchmark-specific inputs. I stopped before a partial download or run could exceed the registered caps.

## Exact commands and evidence

The package install command was `tools/sandbox.sh lund2016-glam-taxi-objective-gap -- bash -lc 'export PATH=/work/renv/bin:$PATH; R CMD INSTALL /work/glamlasso'`; environment and source hash evidence are in `evidence/`. All paper-related commands ran through `tools/sandbox.sh`. The recipe repeats the source install and official supplement fetch attempt. No paper code ran outside the sandbox.

Reopen this result if `SuppMatJCGS.zip` becomes fetchable or a January-only dataset can be obtained within the sandbox limits. Then run the original benchmark before considering any implementation from the paper description.
