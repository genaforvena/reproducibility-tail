# Original artifact and input retrieval attempts

Queue entry: `queue/lund2016-glam-taxi-objective-gap.json`; claim/tolerance unchanged. Queue commit: `51b500b621c574bef8b79f7d361c1e9835ad3f87`.

1. Initial sandbox check command: `tools/sandbox.sh lund2016-glam-taxi-objective-gap -- bash -lc 'R --version 2>&1 | head -3; tar xzf /work/glamlasso_2.0.1.tar.gz -C /work; find /work/glamlasso -maxdepth 3 -type f | sort'`. Result: `bash: line 1: R: command not found`. The CRAN archive had been fetched in fetch mode and its SHA-256 matched the registered `54d80bced01919be3dccfb19dd9a4e08d94928658b319c46a1098c9cc4b607f5`.

2. Following the required G1 recovery, fetch-mode downloaded micromamba 2.10.0 and created `/work/renv` from conda-forge (R 4.2.3, glmnet 4.1_8, Rcpp 1.0.12, RcppArmadillo 0.12.8.4.0, Matrix 1.6_5 and dependencies). The authors' source package `glamlasso` 2.0.1 compiled and installed successfully, and `library(glamlasso); packageVersion("glamlasso")` returned `2.0.1`. Full install output is `original-package-install.log`; environment package URLs are `environment-explicit.txt`. This verifies the package builds and loads, but does not run the taxi benchmark.

3. The paper calls the benchmark scripts/data `SuppMatJCGS.zip`. Two direct fetch attempts at the article's DOI supplement endpoint, `https://www.tandfonline.com/doi/suppl/10.1080/10618600.2017.1279548?download=1` and the same path with `/supp_file/SuppMatJCGS.zip`, returned HTTP 403. No script or input was obtained.

4. The paper's cited data page links to `https://archive.org/download/nycTaxiTripData2013/trip_data.7z`. Its public archive metadata reports 4,102,781,969 bytes for `trip_data.7z` and 1,718,829,339 bytes for `trip_fare.7z`. The sandbox permits at most 2,097,152 KiB per written file and the plant's registered per-run scratch cap is 5 GiB; the cited all-year trip archive alone exceeds the per-file limit and nearly consumes the full run budget before extraction or model execution. The benchmark needs January pickup records only, but the paper's cited source offers the all-year archive, and the supplement that would supply the benchmark inputs is currently inaccessible. No partial or unverified data was used.

Paper evidence: fetched arXiv v4 PDF SHA-256 `3161bfc686bae961d43ee81c08a247822d5f04f17d952ca0c4a59778601c6a43`. Section 4.2 says scripts/data are in the online supplement; Section 4.2.2 describes the first-week Manhattan tensor as 33×81×168 (449,064 cells), with 100 penalty values per design size. See the downloaded paper text in scratch during this wake; the PDF and extracted text were not copied into the report.

Disposition: blocked with `ours = null`. The missing benchmark inputs are not guessed or replaced. Reopen if the named supplement becomes fetchable or a January-only source can be obtained within the sandbox file and per-run disk caps. Then rerun the original package path before any implementation.
