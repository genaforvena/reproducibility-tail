# Method

## The oracle

A reproduction is judged by a rule fixed before the run, never by "it seems to work".
Three levels, strongest first:

1. **Numerical match** — a table or figure value in the paper, rerun within the
   stated tolerance.
2. **Artifact match** — the code runs and its output matches a published reference
   (hash, shape or file).
3. **Runs at all** — builds and finishes. Weak, but most bit-rot dies here.

Each paper ends in exactly one recorded state, and a recorded failure is a valid result.

## Pre-registration

### Locating a claim

Read the paper's results, tables, figure captions and relevant supplement before
proposing a claim. A value may be printed in prose as well as in a table or figure.
Record enough location to find it again: page and section, plus the table or figure
and row, column, panel or caption when applicable. State what the value measures and
the conditions it describes. A search result or abstract alone is not a located claim.

If the paper prints no usable numeric result, check whether the authors' shipped code
includes a test driver and expected output that the method has to compute. That can be
registered as an `artifact-reference` claim under [Where a claim's value may come
from](#where-a-claims-value-may-come-from). If neither the paper nor a suitable
shipped reference contains a checkable result, reject it as `no-numeric-claim`. If a
candidate result appears to exist but its value or location cannot be verified in the
available paper and supplement, use `claim-not-located` and record what was checked.
A located value that cannot support a fixed claim for another reason, such as an
unseeded stochastic result, should use the applicable rejection reason instead.

Before any run, a proposed paper must have these fields in `queue/<paper-id>.json`:

- `paper` — bibliographic identity and a link identifying the paper.
- `code` — the public repository or artifact link, with version or archive details
  identifying the source.
- `field` and `stack` — the research area and the language or toolchain used by
  the paper's code.
- `claim` — one checkable table or figure value, including its location, paper
  value, metric, determinism, and a fixed tolerance (or the applicable
  artifact-reference fields).
- `cost` — estimated CPU time, data size, and data licence.
- `why` — why the candidate qualifies and the registered claim tests the method.

When the scout registers the candidate, it also records the `registered`
timestamp. The rerun mind may not edit the claim or tolerance. If it believes the
claim was mis-specified it notes that back to the scout, who revises it in a new
commit.

Before registration, a proposed entry may be kept in the scout's clone as
`drafts/<paper-id>.json`; it uses the queue-entry fields above except `registered`,
which the scout adds when registering the claim.
Research notes that are not ready for registration may stay in the plant's ignored
scratch area; they are drafts, not queue entries or counted candidates. Only the scout
registers a claim, by adding its queue entry and funnel record when the candidate is
reached in the seeded frame order. Registration is a pre-run record, so a missing host
compiler does not prevent it: for a missing toolchain such as Fortran, the rerun installs
it inside the sandbox during the fetch step and then tries the authors' artifact first
(see G1 below).

## What is excluded

GPU or very large compute, restricted or non-redistributable data, and anything
needing a downloaded dataset above the per-run disk cap. Every rejection is logged
with its reason in the funnel (next section) so the filter can be audited.

## Sampling frames and the funnel

A scoreboard built from whatever the scout found tractable measures the reachable tail,
the most reproducible corner of it, not the tail. A quota of "older work" only asks the
scout to try harder inside a pool it picked. The remedy is to take the choice away:

1. **Frame.** The scout names a sampling frame and lists every item in it in
   `queue/frames/NAME.json` (a library index such as the Computer Physics Communications
   program library, a Netlib or TOMS index, one journal's volumes, a full arXiv listing for a
   category and years). The frame, with its description and source, is the denominator.
2. **Draw.** `tools/frame_sample.py` draws a seeded random order of N items. A frame is
   drawn once and never redrawn to taste. When the draw is used up, `--extend K` appends K more
   items (seeded from what is left; the earlier order never changes), so the count can grow
   but the choice never passes to the scout.
3. **Account.** Candidates are considered in that order, none skipped, and each is one line
   of `queue/funnel.jsonl`: `registered` (becomes a queue entry), `rejected` with a reason
   from a fixed list, or `unreachable`. `checks/funnel.py` fails on a skipped or repeated
   item, a reason outside the list or a missing detail.
   To continue a frame, take the first index in its `NAME.sample.json` order with no matching
   frame-and-index line in `queue/funnel.jsonl`.
4. **Report.** The ledger leads with the funnel: candidates considered per frame, attempted,
   unreachable, rejected by reason, and each stack's share among those considered against
   those attempted, so the survivorship is visible, not assumed away.

`unreachable` is a recorded outcome, not a filter event. It means the code or data is gone
(`unreachable-code`, `unreachable-data`) and the paper does not describe the method well enough
to rebuild it. It must cite at least two fallbacks actually tried (Software Heritage, the
Wayback Machine, Zenodo, an author page, the publisher's supplement, contact with an
author) and the evidence. A paper whose code is gone but whose method is described is not
unreachable: it is attempted as `reimplemented`, with the lost original recorded as
`original_attempt` `not-possible`, and counted as such in the ledger.

Reasons for `rejected`: `paywalled`, `figure-only`, `no-numeric-claim`, `claim-not-located`,
`no-method-description`, `stochastic-no-seed` (results depend on randomness and neither seed nor
code is available), `no-code`, `runtime` (over the cost cap), `machine-dependent`,
`restricted-data`, `gpu`, `other` (needs a `detail`; the ledger flags it when it passes 15%).
Every line also records the paper's `stack`: `Fortran`, `C/C++`, `R`, `Python`, `MATLAB/Octave`,
`Julia`, `Java`, `other`, or `not-stated` when the paper names no language, so the survivorship
table by stack means something. A withdrawn claim moves to `queue/withdrawn/`, never deleted. Frames should cover the older and stranger stacks deliberately (Fortran
or C numerical libraries, Python 2, MATLAB) next to the easy ones; the funnel then shows how
reachable each is, which is itself a finding.

## Verdicts

`reproduced`, `partial`, `not-reproduced (cause: X)`, `blocked`. A
`not-reproduced` verdict is published only after a second pass with a different seed
or environment confirms it. Wording is "could not reproduce under conditions X" with
the evidence linked. Contact with authors (issues, pull requests) is drafted by the
rerun mind and sent only after a human has reviewed the tone.

For numeric point claims, G4 compares the absolute distance from the registered value
with `tol_abs`; a value outside tolerance is a mismatch even when it is smaller or
otherwise more favorable. A paper that reports only a bound cannot be treated as a
point claim for which every value satisfying the bound reproduces; use an eligible
shipped artifact reference, or reject it as `no-numeric-claim`.

## Filling gaps in the artifact

Old artifacts are often incomplete: the command, seed or analysis behind a claim is
missing, a plotting library is gone, or the code simulates but never computes the
reported quantity. The rerun mind fills such gaps itself, and labels what it did:

- Every verdict carries a **basis**: `original` (the authors' code produced the value),
  `patched` (the authors' code plus build or dependency fixes, such as a stub for a
  removed plotting library), or `reimplemented` (new code written by the rerun mind from
  the paper's own description of the method). The ledger shows the basis.
- New code lives under `reports/<paper-id>/impl/`, is CC0, and is kept apart from
  the authors' files so the two stay distinguishable. It is written from the paper's
  text and the authors' code as a specification, and the registered claim and tolerance
  stay untouched.
- A `reimplemented` match is weaker evidence than an `original` one: it shows the
  paper's description is sufficient and consistent, not that the shipped code works. A
  `reimplemented` mismatch is never published as "not reproduced" by itself, because
  the fault may be the new code. It needs a second, independent reimplementation or a
  documented cross-check (for example an analytic limit) before it counts.
- If the paper's description is too ambiguous to implement, or a needed value (a seed,
  a parameter) is genuinely unstated, the verdict is `blocked` and names the exact
  missing specification. Guessing the missing value until the number matches is
  forbidden. An unstated seed is a finding, not a licence to search seeds.
- Effort stays bounded by the scout's cost estimate plus a fixed implementation
  allowance of one wake's worth of work; beyond that the verdict is `blocked` with
  the partial implementation preserved.

## Gates

A result counts only when it passes these gates. Most are checked by a script
(`checks/gates.py`), so a mind's opinion is never the evidence.

| gate | condition | decided by |
|---|---|---|
| G0 admission | the value is located in readable text, the tolerance and its reason are fixed, the claim cannot be met without running the method, and it is labelled deterministic or stochastic with a seed. The queue entry is not edited after a run. | scout; `python3 checks/gates.py --repo .` from the repository root checks that the current queue entry matches the copy at the report's `queue_commit` |
| G1 original first | the authors' own artifact was tried in the sandbox before anything was patched or rewritten. A failed attempt has a log; "not possible" (no code exists) has a reason. | script |
| G2 fidelity | for `patched` or `reimplemented`: each new piece cites the paper's section or equation, and parameters were checked against the paper itself, not only against a replication. A `patched` result whose patch is shown to be build-only or a verbatim extraction (below) needs no paper check | rerun; script for build-only and extraction, recorded in the report |
| G3 replay | `recipe.sh` from a clean directory gives the same value twice, or within a stated Monte Carlo error | script |
| G4 verdict | the verdict is computed from the recorded values and the registered tolerance | script (`tools/build_ledger.py`) |
| G5 independence | a fresh replay confirms it; a `reimplemented` mismatch also needs a second route (analytic limit or second implementation) | scheduled replay, or a fresh rerun wake |
| G6 publication | `not-reproduced` is double-confirmed with a cause named; wording is "could not reproduce under these conditions"; contact with authors waits for a person | script plus a person |

### Keeping the pre-run claim checkable

Registration must be a Git commit before the first run. After that commit, record the full
commit SHA that contains `queue/<id>.json`; before running, confirm the queue file has no
uncommitted changes. Copy that SHA into the report's `queue_commit`. `checks/gates.py`
checks G0 by reading `queue/<id>.json` from that commit and comparing it with the current
registered file, so a report can be checked against the exact claim without relying on a
wall or a rerun's recollection. If the claim needs correction, keep the old run and its
evidence; register the correction in a new queue commit before any subsequent run.

G5 is a scheduled duty, not a promise. From the repository root, run
`python3 tools/replay.py --repo . --id ID`. It wipes the paper's scratch directory, runs
`recipe.sh` from nothing, reads the `VALUE <name> <number>` lines the recipe
prints (one per claimed value) and compares them with the record: the replay agrees only
if the registered tolerance still holds and the number equals the recorded one (exact to 1e-6
relative unless the value carries `replay_abs`). It appends a `kind: clean` entry to
`replayed` and sets `gates.G5`. The `replay-due` duty is RED for any reproduced result with
no clean replay in the last 7 days, and for one whose newest clean replay changed; the
ledger's "last replay" column shows only clean replays.

G1 makes `reimplemented` an exception: the authors' code comes first. When a toolchain is
missing (R, Fortran, Octave), install it inside the sandbox during the fetch step (for
example micromamba) and try again before concluding the original cannot run.

## Build-only patches

Old archives often fail only at the build: a Makefile that cannot find a header, a missing compiler alias,
a library path. Fixing that changes no number, so it has nothing to check against the paper. But "I only
touched the build" cannot be taken on trust, so it is proved from bytes. The recipe takes three manifests of
the authors' source and build-configuration files (code, Makefiles, and files such as `makefile.inc` or `make.inc` that choose compilers, flags and libraries) with `tools/verify_sources.py manifest DIR`: **pre** right after it unpacks the
archive, **mid** after our own patch step and immediately before the build commands, **post** after the
build. Then `tools/verify_sources.py record --repo . --id ID --pre PRE --mid MID --post POST --command CMD`
(one `--command` per build command, exactly as the recipe runs it) copies the manifests into the report and
writes result.json `patch`.

The patch is `build-only` when pre and mid are identical (at least one file compared): nothing we did
changed a source file before the authors' build ran. What the authors' own build tool rewrites between mid
and post is recorded as `tool` changes and shown in the ledger ("patched (build-only; the build tool rewrote
N files)"), but does not disqualify: NTL's configure rewrites `config.h` in place by design.

That leaves one way to cheat, an edit hidden inside the build step, so `checks/gates.py` also requires
`recipe.sh` to call the manifest tool exactly three times, the recorded build commands to appear between
the second and third call, and that whole region to contain no in-place editing (`sed -i`, `patch`,
`git apply`, redirection or `tee`/`cp`/`mv` into a source file, scripted writes). That scan is a heuristic,
not a proof: an edit hidden in a script the build calls is not seen, which is why the label shows what the
build tool rewrote. The gate recomputes everything from the manifests in the report and requires the archive
hash to equal the one registered in the queue entry. Only then is gate G2 satisfied without a paper check.
Any other patch (a modified or removed file, an added stub, a rewrite), apart from the extraction below,
keeps the full G2 check, and a `reimplemented` result can never be build-only.

## Extraction patches

Some archives ship the program and its manual or notes in one file, so the authors' code cannot be
compiled until it is cut out. Copying a contiguous run of lines changes no statement, so it has nothing to
check against the paper. As with build-only patches, this is proved from bytes. The recipe fetches the
archive, checks its sha256, copies one line range of one archive file into a new file, and takes the three
manifests around that step and the build. It records them with `tools/verify_sources.py record ...
--archive-file FILE --range START:END --extracted NAME`, which keeps the copied range as
`evidence/source-range.f`.

The patch is `extraction` only when the patch step added that one file and nothing else (no file modified
or removed), the new file's hash in the mid manifest equals the hash of the kept range, the build commands
meet the same checks as for build-only patches, and the archive hash equals the one in the queue entry. The
result's basis is still `patched`, and G2 is satisfied without a paper check.

The limit: the gate has no archive, so it cannot see that the kept range really is lines START to END of the
authors' file. It checks that the record agrees with itself. What ties the range to the archive is the
recipe, which must fetch the archive, check its hash and cut the range itself on every run, never read the
kept copy, so that the clean replay (G5) repeats the cut from the authors' bytes. The gate does not check
this; whoever reviews an extraction result reads the recipe for it.

Extraction covers one verbatim range and nothing else. Two ranges joined, a reordering, an added line or an
edited line is a `source` patch and keeps the full G2 check.

## Where a claim's value may come from

Normally the value is printed in the paper (`claim.source` = `paper-text`). A paywalled paper does
not end a candidate whose code is reachable: many numerical packages (ACM CALGO and TOMS, the
Netlib libraries) ship a test driver and its expected output with the code, written by the
authors. That shipped reference is the oracle (`claim.source` = `artifact-reference`, the
"artifact match" level above). It tests the bit-rot question directly: does the old code still
build and reproduce its own published output on a modern compiler. Rules: the shipped reference
must be one the code has to compute (not an echo of its input); the report keeps a copy as
`claim.reference.file`, with its `sha256` and `archive` (where and under which hash it was shipped);
the tolerance is fixed before the run, in the queue entry, as for any claim; the ledger marks the
row "[shipped reference output]" because it is weaker than a number the authors printed in a
paper (it shows the code still does what its authors saw, not that the paper's claim holds).

## Exact-string claims

Some papers print a value only as text, for example a constant to 40 decimal places, where a float cannot hold
the digits. Such a value is an exact-string claim when its registered `paper` is a string with at least one decimal
place and its `tol_abs` is exactly half a unit in the last printed decimal (`5e-41` for 40 decimals). Only then does
the verdict compare strings: the recipe's `VALUE <name> <string>` token must equal `paper` character for character,
with no trimming, float parsing or prefix match. Replay compares the raw token the same way.

Any other string `paper` is not a valid claim (blocked, never a pass), and a numeric claim is judged exactly as before.
An exact-string value in a report must match, by name, paper and tolerance, a value the queue entry registered
as a string, so the string cannot be converted after a run.

## Result record and grades

Each report ends with `reports/<id>/result.json`, written by `rerun`:

- `paper` (`short`, `title`, `year`, `doi`), `field` and `stack` (free text, for the report), and `field_class`
  (`biology`, `epidemiology`, `ecology`, `physics`, `astronomy`, `chemistry`, `statistics`, `numerics`,
  `other`) and `stack_class` (`Fortran`, `C/C++`, `R`, `Python`, `MATLAB/Octave`, `Julia`, `Java`, `other`,
  `not-stated`; the language of the paper's own code, not of the rerun) that the ledger counts by
- `claim`: `text` and `values`, a list of `{name, paper, tol_abs, ours}`; `ours` is null when blocked
- `basis` (`original`, `patched`, `reimplemented`), `verdict`, `cause` (see below), `attempt`
- `queue_commit`: the commit of `queue/<id>.json` the run was made against
- `original_attempt`: `{tried, outcome, reason, log}`. `outcome` is how the authors' artifact behaved when run
  as documented: `succeeded` (it ran), `partial` (it ran only through a workaround, or for part of the claim),
  `failed` (it did not run) or `not-possible` (no code exists). The basis must fit it: `original` needs
  `succeeded`; `patched` needs `partial` or `failed`; `reimplemented` needs `failed` or `not-possible`. So a
  per-fit driver around a call that halts is `patched`, never `original`
- `patch` (for a patched basis): `{kind, archive_sha256, compared, ours, tool, build_commands, manifests}`, written by `tools/verify_sources.py record`
- `gates`: `G1`, `G2`, `G3`, `G5`, `G6` each `pass`, `fail` or `na`, and `cross_check`
- `recipe` and `evidence` (paths), `replayed`: a list of `{utc, value, ok}`.
  Evidence paths may be report-relative (`evidence/run.log`) or repository-relative
  (`reports/ID/evidence/run.log`); every listed path must resolve to a file in the
  repository checkout so a fresh clone can inspect the cited evidence.

Grades are computed, not chosen. A: the authors' code, run clean. B: the authors' code with
build fixes. C: reimplemented with an independent cross-check. D: reimplemented only.
X: not reproduced, with a diagnosed cause. "-": blocked or not yet run.

`cause` for anything not reproduced: `dependency-rot`, `missing-code`, `missing-data`,
`unstated-parameter`, `numerical-discrepancy`, `nondeterminism`, `platform`, `other`.

## Presentation

`ledger.md` is generated by `tools/build_ledger.py` from the result records and is never
edited by hand; a duty fails when it differs from the generated text. It holds a scoreboard
(papers by grade, field, stack and decade), one table row per claimed value (paper, field,
year, stack, claim, paper value with tolerance, our value, difference, margin, basis,
gates, grade, verdict, last replay). Margin is the difference as a share of the
tolerance fixed before the run; 80% or more is flagged ⚠, because a different
environment could flip such a result and a table of why papers stopped reproducing.

## Safety

Old research code is untrusted. Every run happens in a sandbox with a read-only root,
writes only to a scratch directory, network only during dependency fetch, and hard
caps on memory, CPU, time and disk.
