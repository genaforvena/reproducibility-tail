# risser2015-convospat-ns4-intercept: blocked (cost cap)

**Verdict: blocked (cause: other, cost cap exceeded). No value was produced, so nothing is reproduced or not reproduced.**

## Claim (registered, unchanged)
- Paper: Risser & Calder, arXiv:1507.08613 (v4 text), Table 4 column NS4, row "beta0 (int.)" = -1.167, tol_abs 0.01.
- Code: CRAN archive convoSPAT 1.1.1 (sha256 fb5239b4ced54e79b00f59e10ca9f419780823fa2d3ff178169dea7b6d51459e), data = the package's own `USprecip97` (1270 sites).

## What ran
- `recipe.sh fetch` (network, sandbox --fetch): R 4.6.2 from conda-forge via micromamba 2.10.0 (sha256 checked), convoSPAT imports from conda-forge, StatMatch 1.4.2 from the CRAN archive (convoSPAT imports it; only its prediction-plot code calls it, `convoSPAT_summplot.R:465`), then `R CMD INSTALL` of convoSPAT 1.1.1. Log: `evidence/recipe-fetch.txt`. The first solve attempt failed because conda-forge has no `r-statmatch`; that is not a result.
- `recipe.sh run` (no network): `impl/run_ns4.R`, NS4 settings as stated in the paper: exponential correlation, mean model `y ~ lon + lat` (summary of Section 7, not verified verbatim), `N.mc = 15`, `lambda.w = 6.0`, `fit.radius = 3.9`, `ns.nugget = TRUE`, `ns.variance = TRUE`. Log: `evidence/run-1-stopped-at-cost-cap.txt`.
- The run printed the 1270-row data and the "9 local models" banner, then took about 6 minutes per mixture component (location 1 started about 17:53Z, location 2 about 17:59Z). It was stopped at about 18:00Z, during location 2 of 9.

## Why it stopped
- The scout's estimate is 9.49 min for the whole NS4 fit (paper's Dual Quad Core Xeon). The rerun estimate on this sandbox is about 50 to 55 min (9 components at about 6 min each), which exceeds the estimate by more than 5x. `docs/method.md` says effort is bounded by the scout estimate plus one wake's allowance, and beyond that the verdict is blocked.
- Likely contributors, not measured: the sandbox caps CPU at 200% (`CPUQuota=200%` in `tools/sandbox.sh`), and the paper's machine may have been faster per core. The package's fit appears single-threaded.

## Unverified items (would affect the value even if the run finished)
- The paper's exact mean model is only summarised from the v4 text ("intercept plus longitude and latitude", from a model summary, not read verbatim). Coordinate scaling (raw degrees vs. a centred or scaled version) is unknown and changes the intercept.
- "K = 15": the package converts `N.mc = 15` to a 3x3 grid (9 components). The paper's "coarse grid K=15" may mean 15 components or a different layout. Not resolved.
- The S/NS column definitions come from a summary, not verbatim.

## Decision needed (not a claim change)
- Resolver: operator. Options: (a) allow a longer wall for this one fit, about 60 min of sandbox time, which is within the sandbox's 3600 s cap only if the wall cap is raised; or (b) ask the scout to re-estimate cost and record the expected CPU time; or (c) accept `blocked` with cost as the cause. The claim and tolerance are not to be edited.
- Recommendation: (a), one pass only, with a second pass only if the first is within tolerance or outside it with a diagnosed cause. Since the run is deterministic, one pass is enough to decide.

## Evidence
- `evidence/recipe-fetch.txt`, `evidence/run-1-stopped-at-cost-cap.txt`, `impl/run_ns4.R`, `recipe.sh`.
- Scratch `/mnt/mishe-scratch/reproducibility-tail/risser2015-convospat-ns4-intercept/` is kept for the next wake's run (it holds the R environment, which is the expensive part). The report's scratch directory is deleted when the report is finished.
