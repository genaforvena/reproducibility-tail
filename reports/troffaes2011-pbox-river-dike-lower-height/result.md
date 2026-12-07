# Troffaes and Destercke (2011): river dike lower expected overflow height

Claim (Section 8.2): lower expected overflow height is 1.515 m. Computed value: 1.515079315788 m. Verdict: reproduced. Basis: reimplemented.

The public arXiv source archive has only `pboxes.tex` and `pboxes.bbl`, so there is no authors' executable to run. The reimplementation follows Eq. (18) and the displayed model in Section 8.2, including its Gumbel flow transform, triangular marginal p-boxes, maximum-distance preorder, Frechet lower bound and lower-expectation integral. The primary calculation uses inverse-function bisection and composite Simpson quadrature. A separate derivative-form evaluation, with endpoint regularization, returned 1.515079277724 m. The two calculations differ by about 0.000000038 m and both are within the registered 0.0005 m tolerance.

Exact command: `bash reports/troffaes2011-pbox-river-dike-lower-height/recipe.sh`. Environment pins and source archive hash are in `evidence/environment-pins.txt`; original artifact assessment is in `evidence/original-attempt.log`; two recipe outputs are in `evidence/recipe-run.log` and `evidence/recipe-run-second.log`. A clean replay is recorded in `result.json` when complete.
