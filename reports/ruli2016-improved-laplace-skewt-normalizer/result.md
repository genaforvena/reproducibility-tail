# Ruli improved Laplace skew-t normalizer

- **Claim:** Section 3.2 reports the improved Laplace normalizing constant 0.9981 for the 10-dimensional t/skew-t density with a=4, c=1, and nu=3. Registered absolute tolerance: 0.00005.
- **Rerun:** 0.998073506939596. The authors’ function returns the log normalizing constant -0.001928351; exponentiating it gives the reported scale. Absolute difference: 0.000026493060404.
- **Verdict:** reproduced.
- **Basis:** original. The CRAN `iLaplace` 1.1.0 source and the authors’ linked `iLaplaceExamples` source at commit `b39fb7da8666d71b3ef57f7320cf0919234e4757` were installed without source edits.
- **Exact run:** `R_LIBS=/work/Rlib micromamba run -p /work/r-env Rscript -e 'library(iLaplaceExamples); x <- iLap_mvskt(a=4, c=1, m=10, df=3); exp(x[1])'` inside `tools/sandbox.sh`. The recipe emits the registered `VALUE` name.
- **Environment:** R 4.5.1; exact conda-forge Linux 64 package URLs are pinned in `evidence/environment-linux-64.explicit`. Package versions and tool versions are in `evidence/environment-pins.txt`.
- **Source hashes:** `iLaplace_1.1.0.tar.gz`: `afbff7fd8f4db88e40d8245472cb6289203ee115460ce1260b126f3bb817e5fc`; `iLaplaceExamples` commit archive: `41a05f3e22786a8cd6da44e9e90e3fea5064c7645c00d4acb43726baddbb6a19`.
- **Evidence:** original install and run logs are in `evidence/`; `recipe.sh` rebuilds from the pinned sources and environment.
