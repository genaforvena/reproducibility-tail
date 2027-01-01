# Pillai, Stuart, Thiery (2012): optimal MALA mean acceptance

**Claim.** Section 3.3 (aap828.tex lines 1197-1199, 1229-1231): maximizing the MALA speed function
h(l) = l·alpha(l), alpha(l) = E[min(1, exp(Z_l))], Z_l ~ N(-l^3/4, l^3/2), gives an optimal mean acceptance
probability of **0.574**. Tolerance: absolute 0.0005, fixed in the queue entry.

**Verdict: reproduced (basis: reimplemented).**

- Paper value: 0.574. Our value: **0.5742356317** (ell* = 1.36174907). Difference 0.000236, within 0.0005.
- Pass 2 (grid 40000, quadrature 400000, fresh run directory): 0.5742356356. Difference from pass 1: 4e-9.
- alpha by direct quadrature and by the closed form 2·Phi(-sqrt(l^3/2)/2) agree to 1e-9 at l = 0.5, 1, 1.5, 2.

**Original attempt.** The arXiv v3 source archive contains the paper TeX, a class file and one EPS figure. It has
no executable author code, so the basis is `reimplemented` (original attempt outcome `not-possible`, logged in
`evidence/fetch.log`).

**Provenance caveat.** The archive's SHA-256 (`ace01cef…f508a736`) does not match the value registered in the queue
entry. The two strings differ in the middle section (`…af7954e8dcd2f508a736` fetched, `…af7951e4d2f508a736` registered). The
content checks pass (`evidence/fetch.log`, `evidence/tex-grep-model.txt`, `evidence/tex-lines-1190-1215.txt`), so the run
is tied to the paper's text. The registered hash is not reproduced by today's download. The hash mismatch is not
resolved here: the registered value is not edited, and someone should check whether arXiv regenerated the tarball.

**Command.** `reports/pillai-stuart-thiery-2012-mala-opt-accept/recipe.sh` (fetch via `tools/sandbox.sh --fetch`, then
two runs of `impl/mala_accept.py` via `tools/sandbox.sh`, each in a fresh directory).

**Environment.** Sandbox Python 3.12.3 (standard library only; no scipy). Erf from `math.erfc`.

**Evidence.** `evidence/fetch.log`, `evidence/run-pass1.log`, `evidence/run-pass2.log`, `evidence/recipe-run.log`,
`evidence/tex-grep-model.txt`, `evidence/tex-g2-parameters.txt`, `evidence/tex-lines-1190-1215.txt`.

**G2.** The model parameters are the paper's own (gamma = 1/3, delta = 2·ell·N^(-1/3), Z_ell's mean and variance,
alpha and h; see `result.json` `g2_basis`). The paper gives no numeric ell*, so the optimizer location is computed,
not checked against the paper.

**Scope.** This verifies the paper's stated numerical claim from its equations. It does not test the MALA theorem itself.
