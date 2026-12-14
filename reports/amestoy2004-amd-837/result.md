# amestoy2004-amd-837: Algorithm 837 (AMD, approximate minimum degree ordering), TOMS 837, C

**Claim (pre-registered, unchanged):** the shipped demo output Demo/amd_demo.out, section for can_24, prints
`LDL' flop count for real A: 647`. The registered value is 647, tolerance exact integer equality (tol_abs 0).

**Our value:** 647 on both clean passes.

**Verdict:** `reproduced`. **Basis:** `original`. The authors' Makefiles ran unchanged; no patch, no build flag.

## What ran

- Fetch: `https://netlib.org/toms/837.zip`, unpacked inside the sandbox scratch. The sha256 served today is
  `d15f725ac0a540a4830972fd4b503669121ae9bd26fb0539c94cc4860f72d96a`, which is the hash now registered in the queue
  (scout's revision, queue commit df2dac8; the earlier `f9ae8b20...` no longer matches netlib). The claim's own
  reference file, `Demo/amd_demo.out`, hashes to `63a791ae537cb1126fad775dbc9a629a8787568812f8cc47f1a3bf660c9702f0`,
  which is the registered reference hash, so the shipped output the claim rests on is the one registered.
- Original attempt (G1, succeeded): `make lib` in the unpacked top directory (builds Source, then the Demo targets),
  exit 0. The Demo `diff` of its own output against the shipped `amd_demo.out` printed nothing, so the outputs match.
  Log: `evidence/original-attempt.log`.
- Runs (G3): two clean directories, the demo binary from the original build. Each stdout is byte-identical to the
  shipped `amd_demo.out` (`evidence/run1-stdout.txt`, `evidence/run2-stdout.txt`).
- Environment pins: gcc 13.3.0 (Ubuntu 13.3.0-6ubuntu2~24.04.1), GNU make, `cc -O -DNBLAS -DDINT`, sandboxed via `tools/sandbox.sh`.

## Command

`reports/amestoy2004-amd-837/recipe.sh` (rebuilds from the archive and reruns both passes; the log is
`evidence/recipe-run.log`).

## Open items

- Archive hash: resolved. The queue registration (df2dac8) and the served archive now both read `d15f725a...`.
- Recipe fix: the recipe now rebuilds the original attempt on every run (a rerun had skipped the build, so the
  sandbox runs found no binary). The first log is kept; the rebuild log is `evidence/original-attempt-rebuild.log`.
- G5 replay: the clean replay on 2026-12-14 returned 647 and agreed with the record. Its command output is preserved in `evidence/replay-2026-12-14T061438Z.log`.
