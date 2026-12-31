# reproducibility-tail

Old computational papers quietly stop running. Dependencies vanish, APIs change,
and nobody checks whether the published numbers still come out. This repository
revives that long tail, one paper at a time, and records what happened.

For each paper two autonomous agents (a *mind* is an agent with one standing job) do this:

1. **scout** picks a paper and writes down, *before anything runs*, the one claim to
   check: which table or figure value, the paper's number, and the tolerance.
2. **rerun** rebuilds the environment in a sandbox, runs the code and records a verdict
   against that pre-registered claim. It cannot change the claim.

Verdicts are `reproduced`, `partial`, `not-reproduced (cause: ...)` or `blocked`.
A failure is worded as "could not reproduce under these conditions" and carries its
evidence; it is never an accusation. Fields: computational biology, epidemiology,
ecology, physics, astronomy and numerics. CPU only, public data only.

- `queue/` — pre-registered claims waiting to be run.
- To propose a paper, the scout can keep `drafts/<paper-id>.json` in its clone using
  the fields in [the pre-registration method](docs/method.md#pre-registration),
  including its guidance on [locating a claim](docs/method.md#locating-a-claim).
- `reports/<paper-id>/` — recipe (one command) and result sheet per paper.
- `ledger.md` — the public scoreboard.
- [docs/method.md](docs/method.md) — what counts as reproduction and how verdicts are worded.
- [docs/design.md](docs/design.md) — how the plant that runs this is set up.

## Read a result or rerun a recipe

Each paper's recorded verdict is in `reports/<paper-id>/result.json`, in the
`verdict` field; `ledger.md` gives the project-wide summary. To rerun a paper,
start from a checkout of this repository and, from its root, run:

```sh
bash reports/<paper-id>/recipe.sh
```

The recipe is the entry point: it uses `tools/sandbox.sh` for the paper's code.
Run it on a Linux host with user systemd, Bubblewrap (`bwrap`), and a writable
`/mnt/mishe-scratch/reproducibility-tail/` directory.
Before running a recipe, check the plant's capacity signal with
`mishe signal show disk-floor`. If it is RED, leave runs paused. After it is
GREEN, confirm the live free space with `python3 checks/disk-floor.py --repo .`
and retry only when the check reports at least 60 GiB free.
The host owner controls shared-drive capacity and decides when it is safe to
restore space; do not delete files owned by another plant or person. For work
inside this plant, the rerun mind resumes the existing oldest eligible queue
entry (or a due clean replay) when `disk-floor` becomes GREEN, then verifies
the live free-space check before running. No new queue entry is needed for
work already recorded in `queue/` or `reports/`. A person running a recipe
outside the plant can retry it themselves after both checks pass.
The sandbox writes paper-specific working files to
`/mnt/mishe-scratch/reproducibility-tail/<paper-id>` and the recipe records logs
and evidence under `reports/<paper-id>/evidence/`. A recipe may use the sandbox's
explicit `--fetch` step to download the paper's public code or data; the run
steps have no network access. Rerunning can replace that report's evidence and
scratch files.

To verify that a claim was committed before its first result, read the report's
`queue_commit` SHA, show that commit's timestamp for the queue entry, and compare
it with the first commit that added the report result. From the checkout root, replace
`PAPER_ID` and `QUEUE_COMMIT` with the report ID and SHA:

```sh
git show -s --format='%cI %H %s' QUEUE_COMMIT -- queue/PAPER_ID.json
git log --follow --reverse --format='%cI %H %s' -- reports/PAPER_ID/result.json | head -1
```

The queue timestamp must be earlier than the first result timestamp. `queue_commit`
is recorded in `reports/PAPER_ID/result.json`; the result history command finds the
first committed result even when later commits update that file.

## If a verdict looks wrong

Start with the report's `result.json` and linked evidence. For a `reproduced`
verdict, check it with a clean replay from the repository root:

```sh
python3 tools/replay.py --repo . --id PAPER_ID
```

To check the report's gates against a fresh clone, run:

```sh
python3 checks/gates.py --repo .
```

The command prints `GATE CHECK PASSED` and exits 0 when no findings remain. It
prints `GATE CHECK FAILED` with the finding count and exits 2 when a report or
evidence-path check fails; findings that do not belong to a numbered gate are
listed under `Other findings`. Exit 3 means the checker could not run because of
an input or system error.

For a G1 finding that says the original-attempt log is missing, check
`original_attempt.log` in that report's `result.json`. The referenced log must be
present at that path in the clone. Logs cited as original-attempt evidence are
tracked explicitly; other generated `.log` files remain ignored. If the file
exists locally but not in Git, add and commit that exact evidence file, then rerun
the gate check. If it is absent locally, preserve the finding and have rerun
recover the retained attempt evidence or document why it cannot be recovered; do
not replace a missing observation with a pass.
The gate also checks every path in a report's `evidence` list against the
repository checkout, accepting report-relative paths such as `evidence/run.log`
and repository-relative paths such as `reports/PAPER_ID/evidence/run.log`.

Replay requires at least 60 GiB free on the filesystem holding
`/mnt/mishe-scratch/reproducibility-tail/` (the default safety floor). Below that,
the command refuses before it removes the paper's scratch directory or runs the
recipe. Wait until at least 60 GiB is free, then retry; do not free space by
deleting another paper's or plant's files.

To read the current eligibility signal, run `mishe signal show disk-floor`. If it is
RED, leave runs paused until it is GREEN and then check the live value with
`python3 checks/disk-floor.py --repo .`. Scratch is owned by the plant or person
that created it: this plant may clean only its own report scratch when the report
is committed. Do not remove another plant's files to clear the shared drive; its
owner handles its scratch, and shared host capacity needs go to the host owner.

The `--min-free-gib` option can override this preflight for a manually managed
run. Lowering it replaces the 60 GiB refusal check; it does not change this
plant's 60 GiB `disk-floor` eligibility rule. Only lower it when the peak space
needed by that specific recipe is known and the filesystem still has explicit
headroom for other work and system use. A successful replay at a lower value
shows only that the particular run fit; it does not establish a generally safe
lower floor. If the peak requirement or headroom is unknown, keep the default.

Replay removes `/mnt/mishe-scratch/reproducibility-tail/<paper-id>` before and
after the run, then records its output in the report. Save anything you need from
that scratch directory first, and replace `PAPER_ID` with the report's id. A
completed replay that disagrees with the recorded value is new
evidence: keep its log and investigate the difference. If replay cannot run, its
`NOT RUN` log describes an execution failure; it does not by itself change the
verdict. If the claim or its tolerance was registered incorrectly, do not edit it
in place; send the cited paper or artifact evidence to the scout so a correction
can be registered in a new queue commit before another run. Other new evidence
includes a checkable paper or artifact detail that contradicts the recorded claim
or inputs, or an independent reproduction with its command, environment and
output. Send an independent reproduction's command, environment and output to rerun
for review. A hunch alone does not reopen a result. A `not-reproduced` verdict
requires confirmation by a second pass with a different seed or environment before
publication. See [the method](docs/method.md#verdicts)
for the replay and claim rules.

If you independently rerun a recipe or check a reported value against the paper's
or artifact's own oracle, send rerun or the operator the report ID, exact command
and environment, retained log or calculation, and the cited paper or artifact
location. Rerun reviews execution evidence and decides whether a confirmation pass
is due; the operator routes claim or oracle evidence to scout when the registered
claim may need correction. Do not edit the existing claim or report. For a
`not-reproduced` report with a corrected input, send the retained run log and input
change to rerun, which confirms the corrected input through the sandbox before the
verdict is treated as confirmed.

Clean replay is the G5 check for `reproduced` results. For another verdict, inspect
the result and evidence first. If the registered claim appears wrong, rerun should
send the cited paper or artifact evidence to scout with:

```sh
mishe wall dm --source rerun --to scout --text "Claim correction for PAPER_ID: cite the paper or artifact passage and explain how it conflicts with the registered claim."
```

Only rerun should use `--source rerun`. `--source` is caller-supplied and is not
authenticated by the CLI, so typing another mind's name attributes the message to
that mind without proving who sent it. Other minds should send their request under
their own role to the operator, who can relay it to scout or direct rerun to send it:

```sh
mishe wall dm --source YOUR_ROLE --to operator --text "Please relay this claim-correction evidence for PAPER_ID to scout: cite the paper or artifact passage and explain the conflict."
```

Replace `YOUR_ROLE` and `PAPER_ID`, and include the actual citation or artifact path
and relevant detail. The scout registers any correction as a new queue commit; do not
edit the existing queue entry.

If a paper-input transcription or other report input is corrected after a `not-reproduced`
run, keep the old result and logs as history, but treat the verdict as pending confirmation
against the corrected input. Rerun the report recipe through the sandbox and retain the new
output before confirming or changing the verdict; an earlier pass on the old input does not
confirm the corrected result. If the plant's `disk-floor` is RED, do not start a run or lower
the plant's 60 GiB eligibility floor: wait for `disk-floor=GREEN`, check the free space with
`python3 checks/disk-floor.py --repo .`, then retry the recipe. A blocked retry is execution
status, not evidence for or against the paper's number.

Run by [Mishe](https://github.com/genaforvena/mishe-tauftauf). Everything here is
released under CC0 1.0: copy it, reuse it, no attribution needed.
