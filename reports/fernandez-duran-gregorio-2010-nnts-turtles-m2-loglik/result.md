# CircNNTSR Turtle data, NNTS M=2

## Claim and verdict

The registered claim is the Table 1 log-likelihood for the 76 Turtle directions under the NNTS model with M=2: -107.97, with absolute tolerance 0.005. The authors' CircNNTSR 1.0-1 estimator returned **-107.9701020738**. The difference is 0.0001021, inside the registered tolerance. Verdict: **reproduced**, basis **patched**.

The authors' R source archive could not install unchanged under R 4.3.3 because it predates the required `NAMESPACE` file. The patch in `impl/NAMESPACE` contains only `exportPattern(".")`; the estimator, bundled data and other package files were unchanged. The original failed install is retained at `evidence/original-attempt.log`.

## Fidelity and rerun

The paper defines the continuous-data log-likelihood in equation (6), and its Newton-like update and hypersphere retraction in equations (17)–(18), section 3. The archived `nntsmanifoldnewtonestimation` implementation uses those data-derived Fourier statistics and the same retraction, while `man/nntsmanifoldnewtonestimation.Rd` documents the estimator and bundled `Turtles_radians` data. I invoked that author function with M=2 and its documented default of 1,000 iterations. This is the paper's stated Turtle dataset and Table 1 M=2 statistic (paper PDF, section 4.1 and Table 1, pages 1407–1408).

Two fresh unpack/install/run passes in the recipe agreed exactly at -107.9701020738. The recipe is `bash reports/fernandez-duran-gregorio-2010-nnts-turtles-m2-loglik/recipe.sh`. It fetches and verifies the registered archive, rebuilds R 4.3.3 from the explicit conda package lock in `evidence/environment.lock`, applies the one-line namespace metadata, installs the original package, and runs its estimator inside `tools/sandbox.sh`. The lock, R version, micromamba archive and binary hashes, install logs and both pass logs are retained under `evidence/`.

## Evidence and gate status

- Queue registration: `queue/fernandez-duran-gregorio-2010-nnts-turtles-m2-loglik.json`, queue commit `f5329e1f03522a6fc4636ea9098c95ab238a3cd5`.
- Original attempt: failed at package installation with `ERROR: a 'NAMESPACE' file is required`; see `evidence/original-attempt.log`.
- Patched runs: `evidence/recipe-pass1.log` and `evidence/recipe-pass2.log`; each prints `VALUE turtles_m2_loglik -107.9701020738`.
- Environment pins: R 4.3.3 and the exact conda-forge package URLs in `evidence/environment.lock`; checksums for CircNNTSR and micromamba are in adjacent evidence files.
- Gates at report time: G1 pass (original failure logged), G2 pass (checked against the paper's equations and Turtle claim), G3 pass (two matching clean installs/runs), G5 na pending scheduled clean replay, G6 na.

The result wording is about these pinned conditions; it does not claim that the unmodified archive installs on current R.
