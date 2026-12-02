# WWGENPV Sample 2 rerun

## Claim

Section 5, Sample 2 reports the unweighted-event cross section at `sqrt(s)=176 GeV` for 10,000 events with initial-state QED corrections and RANLUX seeds `2, 0, 0`: `13.4145179962466 pb`, with fixed absolute tolerance `0.133242395670936 pb`.

## Result

**Verdict: blocked (runtime).** Could not produce a cross-section value under the scout's estimated cost of under 10 CPU minutes. The authors' Fortran source compiled after extracting it from the CPC listing and supplying no-op HBOOK routines for ntuple output, but the seeded event generation was still using 99.9% CPU at 611 seconds. It was stopped at the cost cap. No numerical value was produced; this is not evidence that the registered number fails to reproduce.

## Basis and attempts

Basis is not assigned because no value was produced. The original CPC listing was first compiled unchanged with GNU Fortran 16.2.0 and failed because the package combines fixed-form source, CPC sequence markers, sample job-control input, and published output in one file. The failed compile is in `evidence/original-attempt.log`. The author source itself was then extracted without changing its lines. A small adapter in `impl/hbook_stubs.f` provides no-op HBOOK calls; HBOOK only stores the unclaimed event ntuple, while the registered output is the printed cross section.

## Reproduction command and environment

`bash reports/montagna1995-wwgenpv-adbu/recipe.sh`. The recipe fetches and SHA-256 checks Elsevier's CPC ADBU v1 archive, installs GNU Fortran 16.2.0 in the sandbox, compiles with `-ffixed-form -ffixed-line-length-72 -std=legacy`, then runs the sample 2 input under the registered seed. It records compiler, source, compile and run evidence under `evidence/`. The sample execution is capped at 600 seconds. `evidence/stopped-at-cap.txt` records the observed stopped run and exact run command.

## Evidence and next decision

The archive and paper are in `evidence/ADBU.zip` and `evidence/hep-ph-9506208.pdf`; archive hash is recorded in `evidence/stopped-at-cap.txt`. The run output is empty because termination occurred before the program printed a result. A future complete run within the registered cost estimate, with the printed value inside tolerance, would change this disposition. The archive's sample output confirms the claim and seed, but is not a rerun result.
