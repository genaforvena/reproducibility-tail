# ARVO three-sphere union volume

## Claim

Table 3, row `SA ∪ SB ∪ SC`, volume `144.3669682217146 Å³`, with the registered absolute tolerance `1e-5 Å³`. The input is the three spheres printed in Section 6.2.2: centers `(0,0,0)`, `(2,0,0)`, and `(-0.75, 2.90473750965556, 0)`, with radii 1, 2, and 3 Å.

## Result

The reimplementation returned `144.366968221715496 Å³` on both passes, a difference of `8.96e-13 Å³` from the paper's value. Verdict: **reproduced**, basis **reimplemented**. This confirms the published geometric description can produce the registered number; it does not establish that the unavailable CPC Fortran package runs.

## Original artifact attempt

The authors' CPC package was attempted first through `tools/sandbox.sh --fetch busa2005-arvo-adul`. The exact command was `curl -fL --connect-timeout 20 --max-time 60 -D /work/ADUL.headers -o /work/ADUL.html https://cpc.cs.qub.ac.uk/summaries/ADUL.html`. DNS lookup failed (curl exit 6), HTTP status was unavailable, and zero bytes were returned. The original attempt is preserved in `evidence/original-attempt.txt`. No authors' code was run.

## Implementation and evidence

The Python implementation is in `impl/arvo_union.py`. It follows the stereographic mapping, exposed-surface boundary integrals, projected-circle arcs and orientation from Sections 2.1–2.3, Eqs. (5)–(18), using the registered geometry transcribed from Section 6.2.2. Details and page references are in `evidence/source-notes.md`; the exact input is `evidence/input.dat`.

Exact rerun command: `rtk proxy bash reports/busa2005-arvo-adul/recipe.sh`. The recipe copied the implementation and input into scratch and ran each pass through `tools/sandbox.sh` with no network. Python was 3.12.3; sandbox limits were memory 3 GiB, CPU quota 200%, 3,600-second wall cap, and read-only root. Both pass logs contain `VALUE three_sphere_union_volume 144.366968221715496`; each has SHA256 `9de502768cffabb3d69657a616b69377c8a069a76a7431ac6537b67c851b9b7a`. Failed implementation outputs and the diagnosed clockwise-integration bug are retained in `evidence/implementation-debug.txt`.

Scheduled clean replay (G5): `rtk proxy python3 tools/replay.py --repo . --id busa2005-arvo-adul` exited 0 at `2026-12-02T03:03:49Z`. It ran the recipe from a clean scratch directory and reproduced `VALUE three_sphere_union_volume 144.3669682217155`, agreeing with the recorded value; see `evidence/replay-2026-12-02T030349Z.log`. The replay runner removed this paper's scratch directory after the run. `result.json` now records the clean replay and G5 pass.

The CPC archive remained unavailable, so the result does not verify its original Fortran implementation. No second implementation was used as a cross-check.
