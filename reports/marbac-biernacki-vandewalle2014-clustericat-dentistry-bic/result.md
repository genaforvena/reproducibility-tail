# Rerun result: marbac-biernacki-vandewalle2014-clustericat-dentistry-bic

## Verdict

**blocked**: the paper does not state the effective random seed used by the package. The queue's `set.seed(1)` does not control the authors' native C RNG.

The registered claim is the Table 3 CCM BIC for the dentistry dataset at g=2: `-7473` with absolute tolerance `0.5`. The authors' archive was fetched and the unmodified package was built and run with the paper's Table 3 settings (20 MCMC chains and q_max / stopping criterion 500). Four runs returned `-7472.845`, `-7472.845`, `-7479.403`, and `-7478.136`. The last two are outside tolerance.

Source inspection identifies the cause of the run-to-run variation: `src/BMEclustering.cpp:28` calls `srand(time(0))` on each fit. This resets the native C random generator from wall-clock seconds and ignores R's preregistered seed. Since the paper gives no effective native seed, I cannot assign one value to `ours` or make a reproduction verdict without changing the authors' behavior. I did not patch or tune the RNG.

## Claim and settings

- Source: Marbac, Biernacki and Vandewalle, arXiv:1401.5684, Section 7.1, Table 3, CCM row, g=2; the paper reports `-7473`.
- Frozen queue claim: `-7473`, tolerance `0.5`; queue commit `85dfbc10fd3fb32c7ce46a514b42bb8a2ab8a524`.
- Table 3 settings: 20 MCMC chains and q_max=500. The package API maps these to `strategycat(dentist, nb_init=20, stop_criterion=500)`.
- The registration fixes `set.seed(1)`. It cannot set the native RNG because the package calls `srand(time(0))` internally.

## Original artifact and environment

The publisher archive `Clustericat_0.5.tar.gz` was fetched through `tools/sandbox.sh --fetch`; its SHA-256, `3a402c468cea735554aa87aa5e8196176fea1f7a0490b4c92daa080831e564a9`, matches the queue registration. The original source package was installed and executed without source edits. Two initial build attempts failed because the compiler wrapper was not on PATH; `micromamba run -p /work/r-env` supplied it, after which installation succeeded. All failed and successful build logs are retained.

Environment pins: R 4.3.3, Rcpp 1.0.10, cxx-compiler 2.0.0, GCC/G++ 15.3.0; micromamba 2.10.0. The archive, environment creation, compiler setup, build logs, pass logs and source excerpt are listed under `evidence/`.

Exact run command (executed inside the sandbox):

```sh
/work/bin/micromamba run -p /work/r-env Rscript --vanilla -e 'set.seed(1); .libPaths(c("/work/rlib", .libPaths())); library(Clustericat); data("dentist"); st <- strategycat(dentist, nb_init=20, stop_criterion=500); res <- clustercat(dentist, nb_cluster=2, modal=rep(2,5), strategy=st); print(summary(res))'
```

The clean recipe is `bash reports/marbac-biernacki-vandewalle2014-clustericat-dentistry-bic/recipe.sh`; its clean run printed `VALUE ccm_dentistry_bic_at_g2 -7478.136` (see `evidence/recipe-clean-run.log`). The recipe fetches and checksum-verifies the archive and micromamba, pins the R toolchain, builds the authors' source and runs it in the network-disabled sandbox.

## Gates

- G1: pass — the original archive built and ran; failed setup attempts and the successful build are logged.
- G2: not applicable — no implementation or source patch was made.
- G3: fail — repeated runs under the same registered R seed returned different BIC values; the clean recipe result is also different.
- G5: not applicable to a blocked result.
- G6: not applicable; this is blocked for an unstated effective seed, not a confirmed numerical non-reproduction.

No verdict is assigned from these stochastic outputs. The numerical results are retained as observations, not evidence that the paper's claim is false.
