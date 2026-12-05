# Paper-method evidence

Source: Giordan, Vaggi & Wehrens, arXiv:1410.0793v1, https://arxiv.org/pdf/1410.0793v1.

- Section 3, Eq. (4) defines the damped Newton update. It says the penalty is `diag(Hl(theta))` and `gamma` is positive (PDF pp. 4–5).
- Section 3.1 gives the gain function and damping update, starting `gamma(0)=1`; it fixes `epsilon1=epsilon2=1e-8` and `maxit=1000` (PDF p. 6).
- Section 4.2.2 says skye lavas has three parts and iron is the log-ratio reference (PDF p. 12).
- Table 3 reports skye lavas: LM convergence `yes`, iterations `14` (PDF p. 13).
- Section 4.2 states the Aitchison normalizer has no closed form; its value and derivatives are evaluated numerically. It says Gauss-Hermite integration follows Aitchison (2003), pp. 314–315 (PDF p. 10).
- Section 4.2 states the starting values are the closed-form additive-logistic-normal MLE, described as sample mean and variance of the additive log-ratio transform (PDF p. 10).

The paper does not state the quadrature order/accuracy or the explicit mapping from those ALR estimates to its six natural parameters for the three-part Aitchison model. The paper points to another book for the integration procedure; that source and an author solver archive were not available in the registered artifact. These details can affect the sequence of accepted LM steps and the integer iteration count. No numerical fitting pass was attempted, and the registered claim and tolerance were not changed.
