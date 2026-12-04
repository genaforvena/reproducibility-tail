# CHICOM Test 1 rerun result

## Verdict

**not-reproduced (cause: numerical-discrepancy)**, basis **reimplemented**. The paper reports `STAT = 4.7391`; the paper-based implementation returns `4.739007196858094`, a difference of `0.000092803141906`, outside the registered absolute tolerance `0.00005`. We could not reproduce the printed value under these conditions. The original Fortran program was not executed, so this finding concerns the paper-defined computation and its printed result; it does not establish what the unavailable CPC program would print.

## Claim and method

The claim is Section 3, Test 1 in Gagunashvili (2012): five-bin MODE 1, `NEV = 500`, `NMC = 1000`, with input arrays and output preserved in `evidence/paper-excerpt.md`. The queue entry and tolerance were not edited. The implementation uses Section 2 Eq. 6, with `r_ji = 1` for the paper’s unweighted histograms. Minimizing the resulting objective over shared bin probabilities gives the closed-form value in `impl/chicom_test1.py`.

## Original artifact and independent check

The registered CPC catalogue/archive host `cpc.cs.qub.ac.uk` failed DNS resolution in both the fetch-enabled sandbox and a host fetch; logs are `evidence/cpc-catalogue-fetch.log` and `evidence/cpc-catalogue-host-fetch.log`. This is a failed original-artifact retrieval, not evidence that the program itself fails.

The primary recipe was run twice in the sandbox. Both runs printed `VALUE Test 1 STAT 4.7390071969`; see `evidence/pass1.log` and `evidence/pass3.log`. A separate 60-digit Decimal evaluation produced `4.73900719685809445123643366242622415579092585101985176479` (`evidence/pass2-decimal.log`). An independent numerical minimization of the original Eq. 6 objective, solving its KKT multiplier by 200-step bisection, also prints `4.7390071969` (`evidence/pass4-minimizer.log`). These checks support the discrepancy across implementations and numerical environments. They do not resolve whether the paper’s printed number or its unavailable program is responsible.

## Reproduction command and environment

Run `bash reports/gagunashvili2012-chicom-stat-test1/recipe.sh`. It copies the implementation into the sandbox command and executes it through `tools/sandbox.sh` without network. Environment: Python 3.12.3, standard-library `math`, Linux sandbox; default `tools/sandbox.sh` limits (3 GiB memory, 200% CPU, 3600 seconds). Exact sandbox command: `tools/sandbox.sh gagunashvili2012-chicom-stat-test1 -- python3 -c "$python_code"`. The claim, output and logs are retained under `reports/gagunashvili2012-chicom-stat-test1/`.
