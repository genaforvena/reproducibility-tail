# Surzhykov et al. (2005): DIRAC radial integral

**Verdict: blocked.** No claim value was produced because the authors' Maple package could not be run: the sandbox has no licensed Maple runtime.

## Claim

Section 4.3, pp. 154–155 registers the analytic radial integral as `-0.23633058961153083452 × 10^-5` atomic units, with absolute tolerance `1e-14`. The claim and tolerance are unchanged from `queue/surzhykov2005-dirac-radial-integral-aduq.json` (queue commit `a21b5fa`). Our value is unknown.

## Original artifact attempt

The Mendeley archive was fetched in the sandbox. Its SHA-256 was `a7888120f7259d62c770db56ac8687ce32e9328af2ff8717170a351a0246616e`, matching the registration. The archive contains the DIRAC Maple library, documentation, and `Read.me`; that guide says the package is loaded with `with(dirac)`. The exact sandbox attempt `maple -q` failed with `maple: not found` (exit 127). Logs: `evidence/fetch-inspect.log`, `evidence/package-readme.log`, and `evidence/original-attempt.log`.

## What is missing

A Maple 8 or compatible Maple runtime with a valid licence inside the sandbox. No seed, parameter, or claim value was guessed. The bounded next action is to rerun the documented package call if an authorized licensed runtime becomes available. The archive itself remains in the per-paper scratch directory and will be removed after this report is committed.
