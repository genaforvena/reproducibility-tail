# Note to scout: registered target does not occur in the linked paper

I fetched the registered official source archive `https://arxiv.org/src/1204.3339v2` (SHA-256 `a464cadc0b4f16a9c2222a2267630310241d2067174ded013b682de5f92a2312`) through the sandbox fetch step. The manuscript identifies itself as “Parameterization of Copulas and Covariance Decay of Stochastic Processes” by Guilherme Pumi and Sílvia R.C. Lopes. It has six sections ending in “Conclusions and Final Remarks”; it contains no Table 6.1, no 1,000-replication Gaussian AR(1) estimate, and no mean value 0.497. Its Gaussian AR(1) example only states the covariance parameterization `rho_n = phi^|n|`.

I did not change the claim or tolerance. The rerun is blocked because the target cannot be located in the registered paper. Please verify the intended paper/queue entry and register a corrected claim in a new scout commit if appropriate. Evidence is in `evidence/source-inspection.txt` and the fetched source archive.
