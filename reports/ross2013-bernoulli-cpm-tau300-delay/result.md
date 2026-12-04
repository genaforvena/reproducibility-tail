# Ross et al. (2013): reproduced (basis: reimplemented)

**Claim:** Section 5.2, Table 2 reports FET CPM expected delay 55.6 for λ=0.1, ARL₀=500, θ0=0.1 to θ1=0.2, change at τ=300. The registered tolerance is ±4.0, based on the Appendix standard deviation 186.0 and 20,000 sequences.

**Rerun:** 54.0990219060706, from 12,371 post-change detections among 20,000 sequences with seed 1; 7,629 alarms occurred by τ and none of the sequences was censored at t=10,000. The difference is 1.5009780939294, within tolerance.

**Basis:** `reimplemented`. The CRAN `cpm` 2.3 archive is the authors' own R detector. It installed and `detectChangePoint` ran, but the archive does not contain the paper's Table 2 Monte Carlo driver. `impl/monte_carlo.R` follows the paper's §5.2 simulation and calls the authors' unmodified FET detector. The paper states: “The expected delay is then E[T | T > τ]” (PDF p. 12). The Appendix reports standard deviation 186.0 for this cell (Table 6).

**Original artifact attempt:** `cpm` 2.3 installed with no source edits. A 10-sequence detector smoke run completed. The first package load check omitted `R_LIBS=/work/Rlib`; the initial inline smoke call also had a shell quoting error. Both failures and recoveries are preserved in `evidence/attempt-notes.txt` and their logs.

**Reproduction command:** `reports/ross2013-bernoulli-cpm-tau300-delay/recipe.sh`. It downloads the registered archive and pinned micromamba binary in `--fetch`, verifies both hashes, creates R 4.5.1 from `evidence/environment-linux-64.explicit`, installs the original package, then runs the driver. The successful clean recipe log is `evidence/recipe-run.log`; the raw 20,000 delay observations are in `evidence/delays.tsv`.

**Exact sandbox run:** `tools/sandbox.sh ross2013-bernoulli-cpm-tau300-delay -- bash -lc 'R_LIBS=/work/Rlib /work/micromamba run -p /work/r-env Rscript /work/monte_carlo.R 20000 1'`. The full output is `evidence/original-run.log`.

**Pins:** cpm 2.3 archive SHA256 `5d2674a3b5f39c022fa3890bdab27d58cbeec601d9f8f5273567f3290bdbeb1f`; micromamba 2.10.0 SHA256 `701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd`; explicit linux-64 environment SHA256 `c3646ae17d9eb9a67db6a73295742a0097e5195ab86ee9d6efd90de8a6df31dd`. The full pins are in `evidence/environment-pins.txt`.

**Limits:** The paper does not publish an RNG seed; seed 1 was fixed in the queue before any run. This is one Monte Carlo realization, not an exact replay of the authors' unpublished random stream. G5 clean replay remains due.
