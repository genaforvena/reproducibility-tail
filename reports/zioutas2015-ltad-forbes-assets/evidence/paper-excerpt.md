# Paper details used in the bounded probe

Source: arXiv v1 source archive, `LPLTAD.tex`; archive hash is recorded in `original-attempt.log`.

- Section 2 defines the multivariate objective using the L1 norm and says the high-breakdown coverage is `h = ceil(n/2)`.
- Sections 3–4 give the MILP and LP relaxation, then Algorithm 4.1 repeatedly solves the LP and subtracts its location vector from every observation until the vector is within an accuracy `epsilon` of zero.
- The text says the observations may be “rescalled” without giving a specific transformation.
- Section 5 describes a projected subgradient solver; it names initial weights, step `alpha = 1`, and a tolerance but leaves the numerical values / initialization unspecified.
- Section 6.2 describes the 79-company, six-variable Forbes data and prints the target `LP-LTAD` asset value `2677.21`. This subsection does not report the preprocessing or numerical accuracy setting used for this table. The general definition gives a default high-breakdown coverage `h = ceil(n/2)`, which I used in the diagnostic.
- Section 6 says the experiment solutions were computed with FortMP/QMIP. That solver is not included in the arXiv source archive.

The exact public data bytes used for the diagnostic run are `companies.txt`; the DASL download labels the dataset free use and has 79 data rows. The raw-data LP probe used `h=40` and an implementation convergence threshold of `1e-8`; its final selected-subset asset median was `1192.5`. This is diagnostic only: the source's unspecified rescaling and real-data run settings prevent treating it as the paper's fully specified procedure.
