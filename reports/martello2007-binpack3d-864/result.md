# TOMS 864 — Martello, Pisinger, Vigo, den Boef and Korst (2007), 3DBPP

**Verdict: reproduced** (basis `original`, grade A by the ledger). The registered
shipped-reference value was computed by the authors' own unchanged code.

## Claim

`queue/martello2007-binpack3d-864.json` registers one value from line 3 of the
shipped `C/Dp/Drivers/res1` member of Netlib `864.zip`:

```
 1 : lb 18 z 18 node         0 iter         2 time   0.02
```

`driver.c` prints `z=ub` after `binpack3d` solves the generated instance. With
`data1` (35 40 4 0 0 0 0) and `srand(v+n)=36` for v=1, the instance is
deterministic; the same row prints `lb=18`, so the algorithm certifies 18 bins
as optimal. The machine-dependent `time` column is not part of the claim.
Tolerance 0 (an exact integer bin count), fixed by the scout at
2026-11-30T14:46:48Z before any run.

- Ours: **18**, difference **0**.
- Basis: `original`; the authors' `src.c` and `driver.c` ran unmodified.

## What ran, and where the evidence is

Fetched `https://www.netlib.org/toms/864.zip` inside `tools/sandbox.sh --fetch`
and checked `sha256 749fa0e1dccf0d64b5aa39630c9dd188eaaaa282c5d6e3020241c1407e83110e`
(90408 bytes; `evidence/fetched-sizes.txt`). The zip was unpacked with Python's
`zipfile`, never executed. All four pinned members hash-match the registration
(`evidence/member-hashes.txt`): `src.c` `c9b44eb2…96e`, `driver.c` `57a0f6fd…2cf`,
`data1` `21c80565…110`, and the 952-byte `res1` `84982b26…379`, kept as
`evidence/reference/res1.txt`.

G1 original attempt and pass 2, both through `tools/sandbox.sh` (read-only root,
no network, scratch on the spare drive):

```sh
gcc -ansi -o 3dbpp -O5 \
  /work/pre/864/C/Dp/Src/src.c /work/pre/864/C/Dp/Drivers/driver.c -lm
timeout 600 ./3dbpp < /work/pre/864/C/Dp/Drivers/data1
# pass 2: fresh unpack of the same zip bytes, -ansi -O0 into a separate directory
```

`evidence/original-attempt.log` and `evidence/pass2-run.log` both record
`build_exit=0` and `run_exit=0`. Compiler: `gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1)
13.3.0`, already in the sandbox image. The compiler emitted only
`-Wunused-result` warnings for unchecked `scanf`/`fscanf` returns in the
authors' driver; run stderr was empty. Both runs print TEST 1 `lb 18 z 18 node
0 iter 2`; the parser requires exactly one TEST 1 row in the reference and both
runs, and requires all three z values to equal 18 before printing
(`evidence/values.txt`).

`bash reports/martello2007-binpack3d-864/recipe.sh` prints:

```
VALUE TEST 1 z (shipped C/Dp/Drivers/res1) 18
```

## Negative results kept

The runs are not byte-identical to the shipped `res1`: every `time` column is
0.00 here versus 0.01–0.10 shipped, and the final average `time` is 0.00 versus
0.02. All other columns and lines match. `time` is wall/CPU-clock dependent and
explicitly excluded by the registration; the diffs are kept in
`evidence/diff-pass1-vs-reference.txt` and
`evidence/diff-pass2-vs-reference.txt`. Pass 1 and pass 2 stdout are
byte-identical (`evidence/diff-pass1-vs-pass2.txt` is empty). The first fetch
attempt used the archive paths without the top-level `864/` directory and
failed at `sha256sum`; the corrected fetch and all subsequent runs used the
actual member paths. No source patch was made.

`Doc/readme.txt` in the archive states the code may be used free of charge for
research and academic purposes only; redistribution follows the Netlib/ACM
terms under which the archive was fetched.

## Rebuilding

`bash reports/martello2007-binpack3d-864/recipe.sh` fetches and hash-checks the
archive, unpacks it, builds and runs both passes, and prints one `VALUE` line.
`tools/replay.py --repo . --id martello2007-binpack3d-864` wipes the scratch
directory and reruns the same recipe for G5.

A clean replay at 2026-11-30T15:20:24Z (6 s, scratch wiped first) reported
`AGREES`; its log is `evidence/replay-2026-11-30T152024Z.log`.
