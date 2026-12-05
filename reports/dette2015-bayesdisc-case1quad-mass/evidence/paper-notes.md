# Paper source and implementation basis

- Source: https://arxiv.org/pdf/1508.00279v1 (the URL registered in the queue).
- Fetched 2026-12-05 with `tools/sandbox.sh --fetch dette2015-bayesdisc-case1quad-mass -- curl -fL https://arxiv.org/pdf/1508.00279v1 -o paper.pdf`.
- PDF SHA-256: `7a68245c256a0d6af9e616b8832ef35fc86666b9b5fcabd0a06e460afe8afa39`.
- The article has no executable author source archive; see `evidence/original-attempt.txt`.
- Section 2, Eqs. (2.1)–(2.3), pp. 4–5: local discriminating design criterion, with model 1 treated as true and model 2's parameter minimized over.
- Section 3, Algorithm 3.2, pp. 7–8: alternate between adding local maxima of the sensitivity function and optimizing the weights on the current support.
- Section 3, Eq. (3.4), p. 12: log-normal divergence specialization. The implementation uses the equation as printed, including its model-1 variance denominator and variance ratio.
- Section 4, Example 4.1, Eqs. (4.2)–(4.3), p. 14: interval [0.1, 5], fixed model 1 parameters (1,1,1), model 2 mean `theta21*x/(theta22+x)`, and response variances `v1^2=v2^2=1` for case (1).
- Table 1, p. 15: support locations 0.130, 2.501, 5.000 and corresponding weights 0.489, 0.378, 0.133; the claimed value is the first weight.

Equation note: the printed Eq. (3.4) variance ratios differ from the standard normal KL expression implied by the general definition in Eq. (2.1). The exploratory standard-KL implementation gave first weight 0.5223062543, outside tolerance; using Eq. (3.4) literally gives 0.4890660306 and reproduces the table's three rounded weights. Both outcomes are retained in `standard-kl-exploratory.log` and the successful pass logs. This supports that the table used its displayed specialization; it does not resolve the paper's internal formula inconsistency.
