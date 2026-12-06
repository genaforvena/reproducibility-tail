# Zioutas et al. (2017): Forbes LP-LTAD asset estimate

**Verdict: blocked** (basis `-`). The paper reports `2677.21`, but its real-data subsection does not specify the rescaling applied to the six variables, and Algorithm 4.1 does not give a numerical LP accuracy setting. The paper's Section 2 says observations are rescaled without defining how. I used the general high-breakdown default `h=ceil(n/2)`, but did not guess or tune a rescaling.

## Claim

Section 6.2, Table 2, row LP-LTAD, column Assets: `2677.21` million, with the frozen absolute tolerance `0.01`. The queue entry was not edited; the last commit touching it is `5fced141eaa3e7d98c1d9e89b04ea0c17d62a11b`.

## Original artifact

The registered entry identifies no executable implementation. I fetched the official arXiv v1 source archive in the sandbox; its only members are `LPLTAD.tex` and `svjour3.cls`. The paper says FortMP/QMIP was used, but the solver and driver are not included. The exact fetch and disposition are in `evidence/original-attempt.log`.

## Diagnostic probe

The current DASL text download contains 79 cases and is retained byte-for-byte in `evidence/companies.txt` (SHA-256 `dc0476ae10ffdbf420a43aa05afebeee836a6b76871ee03500aa2d4b70a100ee`). I implemented the LP relaxation and iterative data translation described in Sections 3–4 and ran it in `tools/sandbox.sh` with Python 3.12.3 and SciPy 1.15.2. With raw variables and `h=40`, the final LP selected 40 cases whose asset median was `1192.5`; see `evidence/pass1-corrected.log`. An earlier diagnostic mistakenly reported the sum of translations as the estimate; that failed attempt is preserved in `evidence/pass1.log` and is not used as a claim value.

The probe environment was Python 3.12.3, SciPy 1.15.2, and NumPy 2.4.6; the resolved package builds are in `evidence/environment-lock.json`. The exact sandbox invocation is in `evidence/probe-command.txt`. The probe does not resolve the missing preprocessing and solver settings, so it is not reported as a reproduction or a numerical failure. `ours` remains null. The full method excerpt and limits are in `evidence/paper-excerpt.md`; the requested scout action is in `note-to-scout.md`.
