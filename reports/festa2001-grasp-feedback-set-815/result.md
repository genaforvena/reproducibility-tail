# TOMS 815 — Festa, Pardalos & Resende (2001), GRASP feedback arc set

## Claim and verdict

Registered claim (queue commit `8506e8697e9a4fe8e00c67138a7a68aef137d661`,
unchanged): the authors' shipped `Fortran/Sp/Drivers/res1.1`, produced by
`driver1.f` on `data1` with `dflset` defaults, prints
`size of feedback arc cutset: 3`. Paper value **3**, absolute tolerance **0**
(integer cardinality, fixed before the run).

**Verdict: reproduced. Basis: patched (build-only).** Our value **3**;
difference 0. Both the `-O0` and the fresh `-O2 -ffp-contract=off` runs produced
output byte-identical to the shipped reference (sha256
`8f45b91b17ee9c4c9ff95ff983ab3550cd1c70fb991b35581043ffdca0b1aa37`).

## Environment pins

- Archive `https://www.netlib.org/toms/815.gz`, 587720 bytes, sha256
  `dcc569f98fa1a05d2ec85997a54b516073380f9736f15272ebd3949193703c36` — matches
  the scout's pre-run pin. Unpacked by verbatim here-document extraction; the
  shell archive was never executed. Pinned members: `data1`, `res1.1`,
  `driver1.f`, `src1.f` (hashes in `evidence/member-hashes.txt`).
- Compiler: GNU Fortran 16.2.0 (conda-forge gcc 16.2.0-7), installed by
  micromamba under `/work/env` inside the sandbox's `--fetch` step, because the
  shipped `Doc/Makefile` names `/opt/NAGWare/bin/f95`, which is absent.
- Sandbox: `tools/sandbox.sh` with read-only root, per-paper `/work` scratch,
  no network except fetch, 3 GiB memory, 200% CPU, 300 s run timeout.

## Attempts (G1)

1. `make res1.1` in a fresh directory holding the unmodified shipped
   `Doc/Makefile`, `driver1.f`, `src1.f` and `data1`:
   `/opt/NAGWare/bin/f95: No such file or directory`, `make_exit=2`
   (`evidence/original-attempt.txt`).
2. Same Makefile and sources with `FC=/work/env/bin/gfortran FFLAGS=-O0`: the
   first retry failed only because the shipped rule invokes `obj1` without
   `./` (`obj1: not found`, `evidence/retry-make-path-fix.txt`). Adding the
   build directory to PATH — an environment change, not a source edit — gave
   `make_exit=0` and a generated `res1.1` byte-identical to the reference
   (`evidence/retry-make-success.txt`).
3. Recorded build: the same unchanged sources compiled directly with
   `gfortran -O0 -c …`, linked with `gfortran -O0 …`, then `driver1.f` run on
   `data1` in a fresh directory. Three `verify_sources.py` manifests around the
   build prove no source changed before compiling (patch kind `build-only`).

## Exact commands

Recorded build (inside `tools/sandbox.sh festa2001-grasp-feedback-set-815 -- …`):

```
gfortran -O0 -c /work/tree/Fortran/Sp/Src/src1.f -o src1.o
gfortran -O0 -c /work/tree/Fortran/Sp/Drivers/driver1.f -o driver1.o
gfortran -O0 src1.o driver1.o -o obj1
cd /work/run1 && timeout 300 /work/build1/obj1 < /work/tree/Fortran/Sp/Drivers/data1 > out.txt
```

Second pass: same sources with `-O2 -ffp-contract=off` in `/work/build2`, run in
`/work/run2`. Full sequence: `bash reports/festa2001-grasp-feedback-set-815/recipe.sh`.

Observed from both outputs:

```
     size of feedback arc cutset:              3
```

Evidence lives in `reports/festa2001-grasp-feedback-set-815/evidence/`, including
the shipped reference and its input under `evidence/reference/`, the three
manifests under `evidence/manifests/`, and the two run logs. The ACM article was
not read; this is a shipped-reference (artifact match) result, not an
independent confirmation of a number printed in the paper text.

Verification: `python3 tools/replay.py --repo . --id festa2001-grasp-feedback-set-815`
at 2026-11-30T15:55:59Z wiped the scratch directory and reran the recipe from
nothing; it reported `AGREES` in 63 s and appended a clean replay entry to
`result.json`. `tools/build_ledger.py`, `checks/gates.py` (all reports pass),
`checks/replay-due.py` and `checks/disk-floor.py` (73.8 GiB free) pass.
