# Du et al. (2015): out-of-tune SR STADD

**Claim:** Section 3, Table 2, ARL target 100, putative post-change mean 0.1 and true post-change mean 1.0: stationary average detection delay (STADD) is 9.86, with registered absolute tolerance 0.05. The claim and tolerance were not edited.

**Rerun:** 9.86849600, absolute difference 0.00849600, within tolerance. The fixed-seed Monte Carlo estimate has estimated standard error 0.01213707 and rough 95% interval [9.84470733, 9.89228467], which contains the paper value. Verdict: **reproduced** under this Monte Carlo estimate. Basis: **reimplemented**.

**Original artifact:** The authors' arXiv source archive was fetched in the sandbox (SHA-256 `700f1dd4ed344662131c5e8c15679865ab0c64049a55765385842fec3e8cc00b`). It contains the manuscript, bibliography, class file and figures, but no executable implementation or driver. The original attempt was not possible; details are in `evidence/original-attempt.txt`.

**Implementation:** `impl/stadd_mc.py` samples stationary pre-change SR states and simulates post-change detection delays using the Gaussian likelihood ratio and SR recursion specified in Section 3. The registered parameters are used: pre-change N(0,1), true post-change N(1,1), anticipated mean 0.1, and threshold 94.34 from Table 1 for ARL target 100. The paper says its own results used MATLAB integral-equation methods; those methods are not supplied in the archive, and this result uses a Monte Carlo route instead. Two clean runs of the fixed-seed recipe both returned 9.86849600. Environment: CPython 3.12.3, standard library only.

**Recipe:** `reports/du2015-shiryaev-roberts-stadd-0p1-1p0/recipe.sh`. It clears the per-paper scratch directory, copies the implementation, then runs it through `tools/sandbox.sh` with networking disabled. Full logs and source notes are under `evidence/`.
