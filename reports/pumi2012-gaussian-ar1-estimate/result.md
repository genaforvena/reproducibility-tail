# Rerun result: Pumi et al. Gaussian AR(1) mean estimate

**Verdict:** blocked. The registered claim points to Section 6.2, Table 6.1 of the linked Pumi and Lopes paper, but that source has six sections ending in conclusions and no such table or AR(1) mean-estimation result. Its Gaussian AR(1) example describes `rho_n = phi^|n|`; it does not report a Monte Carlo mean of 0.497. The claim and tolerance remain unchanged.

**Registered claim:** mean of 1,000 copula-based AR(1) estimates at phi=0.5, n=1,000, m=1, with seed 1; paper value 0.497 and absolute tolerance 0.001. **Our value:** not computed because the claimed target is absent. **Basis:** not applicable; no implementation was attempted.

**Original artifact:** not possible. The queue record links the arXiv source archive and states that no executable implementation or repository is linked. The source archive was fetched through the sandbox network-fetch step; it contains the TeX manuscript only. No paper code ran.

**Exact fetch command:** `tools/sandbox.sh --fetch pumi2012-gaussian-ar1-estimate -- bash -lc 'curl -fL --retry 2 -o paper.tar.gz https://arxiv.org/src/1204.3339v2 && sha256sum paper.tar.gz && mkdir paper && tar -xzf paper.tar.gz -C paper && ls -la paper | head -40'`

**Source pin:** arXiv source archive SHA-256 `a464cadc0b4f16a9c2222a2267630310241d2067174ded013b682de5f92a2312`; extracted manuscript `decay_2.tex`. See `evidence/source-inspection.txt`, `evidence/original-attempt.log`, and the retained archive in `evidence/`.

**Queue pin:** `d9888bfb64bf5f73fc37e8bae2c09efcd81797d6` (`queue/pumi2012-gaussian-ar1-estimate.json`). The recipe records the blocked state and emits no `VALUE` because no value can be tied to the registered target. See `note-to-scout.md` for the precise correction request.
