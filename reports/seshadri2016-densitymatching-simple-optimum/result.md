# Rerun result: seshadri2016-densitymatching-simple-optimum

## Verdict

**reproduced**, basis **reimplemented**.

The registered claim is the Section 5.1/Table 1 optimal parameter `s = 0.3467` at 10,000 quadrature points, with absolute tolerance `0.00005`. The paper-based closed-form solution is `0.346734173021`; the absolute difference is `0.000034173021`, within the registered tolerance. The claim and tolerance were not edited.

## Original artifact and implementation

The registered code release was fetched inside `tools/sandbox.sh --fetch` and checked out at commit `f7f3d2a433807658cdce6ff46d2fede706633c7e`. Its README describes the NACA0012 airfoil case and lists NumPy, SciPy and SU2; the tracked MATLAB runfile calls the airfoil/CFD path. The tracked release contains no simple-response example or driver for Section 5.1, so that exact claim could not be run from the authors' artifact. The inspection command and output are retained in `evidence/original-inspection.txt`.

`impl/simple_response.py` reimplements Eqs. (23)–(26) from the paper. For the stated normal response and uniform target, the objective reduces to

`d(s) = 1 + 1/(2*sqrt(pi)*s) - 2*erf(1/(2*sqrt(2)*s))`.

Setting its derivative to zero gives the unique positive minimum `s = sqrt(1/(8*ln(2*sqrt(2))))`. This evaluates the paper's stated integral directly rather than guessing a finite integration interval for its 10,000-point trapezoidal rule. The source details checked against the paper are summarized in `evidence/paper-method.txt`.

The paper's secondary Table 1 distance is `0.016022`; the same exact Eq. (26) evaluated at the optimum gives `0.112166126406`. This discrepancy is retained as a secondary finding. The queue registered only `s` as the claim, so it does not change the verdict or introduce another claim.

## Repeated passes

Two fresh recipe invocations each removed and recreated the scratch directory and produced `VALUE simple_response_optimal_s_10000 0.346734173021` and `CHECK simple_response_minimum_distance 0.112166126406`.

- Pass 1: `bash reports/seshadri2016-densitymatching-simple-optimum/recipe.sh`; evidence `evidence/pass1-final.log`.
- Pass 2: `bash reports/seshadri2016-densitymatching-simple-optimum/recipe.sh`; evidence `evidence/pass2-final.log`.

Environment: Python 3.12.3, standard library only; `tools/sandbox.sh` with read-only root, no network during runs, 3 GiB memory cap, 200% CPU quota and 3600-second wall limit. The sandbox printed the Python version in each pass log.

Queue commit: `d3f7335a08adb6bfbd2d1780400f6a2e6b561952`.

Gates: G1 pass (the registered artifact has no Section 5.1 implementation), G2 pass (equations and parameters checked against the paper), G3 pass (two clean recipe runs agree), G5 pass, G6 not applicable.
