# dou2013-bernstein-em-mouse-aic-2-3: blocked

**Claim.** Section 4 and Table 1 (row m=2, column n=3): minimum AIC of the EM-fitted Bernstein copula over the (m,n) grid, female consomic mouse TG-HDL data, 5210.52 (tol 0.05).

**Verdict.** blocked. Basis: none (no run was made). No value was measured, so `ours` is null.

**Cause of the block (missing-data).** The paper's data URL http://molossinus.lab.nig.ac.jp/phenotype/index.html returns HTTP 301 to http://molossinus.nig.ac.jp/phenotype/index.html. That target does not answer within 25 s. The 301 that the old host gives also points to https://molossinus.brc.riken.jp/mogplus/, which returns HTTP 000 (no response). The Wayback snapshot returns HTTP 000 from this host. Probes were run at 00:55Z, 00:58Z and 02:00–02:02Z on 2027-01-02. Log: `evidence/data-host-probe-2027-01-02T0200Z.log`.

**What the block needs.** The data host, or another copy of the Takada et al. (2012) female consomic TG/HDL table. Once the rows are available, the rerun would be reimplemented from the paper (EM, Silverman bandwidths, AIC with k derived from constraint (1)). The rerun does not choose k to fit the value.

**Reoffer.** Retry the data host on a later wake. If the data are still unreachable at the 1 h reoffer, leave this entry blocked.

**Environment.** Host: this plant, sandbox not used (no paper code exists; no download of data succeeded). Command: the probes listed in the evidence log.
