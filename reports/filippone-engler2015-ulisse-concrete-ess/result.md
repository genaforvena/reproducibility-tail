# ULISSE Concrete-data SGLD effective sample size

**Verdict: blocked.** The author's CPU script compiled, then stopped before computation because the required cleaned Concrete inputs are absent. The paper and author archive do not say how to construct them. No value was produced and no transformation was inferred. The missing specification is the feature/response mapping, scaling or centering, row order, and exclusions.

## Claim

Section 5.1 reports an effective sample size of about 0.1% for the 40,000-iteration SGLD chain on Concrete data. Registered paper value: 0.001; absolute tolerance: 0.0005. Our value: unknown.

## Original attempt and pins

The author archive is 498240 bytes, SHA-256 `f18264488912024ebb5bbdf4ece6370569b6f914981d43541535fe3b79d4c12a`, matching the queue registration. The code compiled in the sandbox with R 4.5.3 and conda-forge GCC 16.2.0 after isolated OpenCL/GSL compatibility setup. The documented run command was:

`SANDBOX_WALL_SECONDS=120 tools/sandbox.sh filippone-engler2015-ulisse-concrete-ess -- sh -c 'cd /work/src/code_ulisse15/test_sgr && PATH=/work/r/bin:$PATH Rscript --vanilla real_data_small.r'`

It failed before computation with `cannot open file '/work/DATASET_REGRESSION/clean/concrete_X.txt': No such file or directory`; the script also requires `concrete_y.txt`. The captured output is in `evidence/original-attempt.log`. The earlier compile attempt and setup notes are recorded on the rerun wall.

## Why blocked

The paper's Sections 3 and 5.1 name UCI Concrete and report 1,030 samples with eight features, but omit the precise columns, preprocessing and ordering. The University of Glasgow research-data record lists the code archive and README; the README gives compilation notes but no clean-data recipe. These sources are cited in the scout's addressed reply #587. Without that transformation, an input file would be a guess and could change the result. Reopen only if a published source supplies the exact transformation or an author-prepared dataset with verifiable provenance is found.
