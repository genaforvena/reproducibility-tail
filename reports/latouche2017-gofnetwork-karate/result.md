# Latouche et al. (2017): GOFNetwork karate posterior probability

## Claim

Section 5.2, Table 2 reports the karate network estimate `p(H0|Y)=3.38e-2`. The preregistered tolerance is `0.00005`. The queue fixes seed 1 and specifies `K=1..16` with 20 initializations per K.

## Result

**Verdict: blocked.** No claim value is recorded. The article does not state the seed used to produce Table 2. Although the queue selected seed 1 before this run and the shipped `mixer` manual documents `setSeed`, that establishes a repeatable new run only; it does not identify the random state behind the paper's reported value. `docs/method.md` requires an unstated seed to be named as the blocker rather than searched or guessed.

The authors' source archives matched the registered hashes. The unmodified documented `mixer` installation failed under gfortran 16.2.0 with a legacy Fortran argument-rank mismatch. A compiler compatibility flag allowed `mixer` to build; `gofNetwork` also required the omitted `lattice` dependency. The supplied `example_clean.R` began its fit but stopped at `plot(res)` with `Error in xy.coords(...): 'x' is a list, but does not have components 'x' and 'y'`. That example uses `qmax=10` and `nbrepeat=1`, not the registered `K=1..16` and 20 repeats, and it does not produce the claim value before stopping. I did not tune or substitute a seed, and did not publish a numerical verdict.

## Commands and environment

- Original build attempt in the sandbox: `R CMD INSTALL mixer_1.9.tar.gz` (exit 1).
- Recovery build attempt in the sandbox: `R_MAKEVARS_USER=/work/Makevars`, with `/work/Makevars` containing `FFLAGS += -fallow-argument-mismatch`; then `R CMD INSTALL mixer_1.9.tar.gz` and `R CMD INSTALL gofNetwork_1.0.tar.gz` (the package build completed after installing `lattice`).
- Authors' example attempt in the sandbox: `Rscript example_clean.R` (exit 1 at `plot(res)`).
- Environment: Linux x86_64; conda-forge R 4.4.3 for the first mixer build, then R 4.5.3 after adding conda-forge `r-lattice`; gfortran/g++ 16.2.0; Rcpp 1.1.2, RcppArmadillo 15.6.2_1, doMC 1.3.8, foreach 1.5.2, iterators 1.0.14, lattice 0.23_1. The source versions are mixer 1.9 and gofNetwork 1.0.
- Author archive SHA-256: `gofNetwork_1.0.tar.gz` `e91bf550d90da078430cee5648fb01855c28ef3c372cd60a8e9026bfe8dee90a`; `mixer_1.9.tar.gz` `67147b4592efa824aba91043d9d1a24ac64d9eed1524bc23665df3feb6cb6c23`.

## Evidence

- Original compiler failure: `evidence/original-mixer-build.log`.
- Compiler-flag recovery build: `evidence/compiler-compatibility-build.log`.
- gofNetwork package installation: `evidence/gofnetwork-build.log`.
- Authors' example output and plotting failure: `evidence/original-example.log`.

No claim-level recipe is recorded because the paper's undisclosed seed blocks a valid comparison to its table value.
