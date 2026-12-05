# Dette et al. (2015): case (1), quadratic-programming design weight

## Claim

Table 1, case (1), quadratic-programming method: weight at the first support point
`x=0.130`, printed as `0.489`; registered absolute tolerance `0.0005`.

## Result

The reimplementation gives `0.489066030639`, an absolute difference of
`0.000066030639`, inside the registered tolerance. Verdict: **reproduced**;
basis: **reimplemented**. The clean recipe was run twice from an empty scratch
directory; both passes returned the same value. Logs: `evidence/pass-1.log` and
`evidence/pass-2.log`.

The computed support output was approximately `(0.13045, 2.49850, 2.49867,
5.00000)` with weights `(0.48907, 0.37783, 0.00007, 0.13304)`. The extra
near-duplicate support has mass below the paper's stated `m^0.25` pruning
threshold. The three substantive masses round to the paper's `(0.489, 0.378,
0.133)`. The claimed first weight is within the registered tolerance.

## Method and evidence

The authors' executable code was not available: the queue links only the paper PDF
and explicitly states that no executable author archive is linked. The paper's
model, interval and variance case are specified in Example 4.1, Eqs. (4.2)–(4.3),
p. 14; the target appears in Table 1, p. 15. The implementation follows Algorithm
3.2's support exchange and optimizes the finite-support criterion from Eq. (2.2),
using the log-normal expression printed in Eq. (3.4), p. 12. It uses positive
two-parameter values for model 2 and a multi-start numerical minimization. New code
is in `impl/reproduce.py`.

The printed Eq. (3.4) is inconsistent with the general KL definition in Eq. (2.1)
if interpreted as the usual direction `KL(f1 || f2)`. A separate exploratory pass
using that standard expression gave weight `0.5223062543`, outside tolerance. The
literal Eq. (3.4) implementation gives the Table 1 weights. The mismatch is kept as
a limitation in `evidence/paper-notes.md`; it does not change the registered table
claim or its tolerance.

## Rebuild

Run `bash reports/dette2015-bayesdisc-case1quad-mass/recipe.sh` from the repository
root. It pins Python 3.12.3 from the sandbox image, NumPy 2.2.6 and SciPy 1.15.3,
installs them during the network-enabled fetch step, and runs the implementation
offline through `tools/sandbox.sh`. The recipe prints one `VALUE` line for the
registered value. Source URL and PDF hash are in `evidence/paper-notes.md`.
