# Algorithm 740 — Jones & Plassmann (1995): reproduced

**Claim (registered 2026-11-30T13:33:23Z, unchanged).** In the single self-extracting
Fortran source shipped in `https://www.netlib.org/toms/740.gz`, the authors' `c*** output`
block at lines 1790–1886 prints, for the fixed 20×20 arrowhead matrix and the STANDARD
incomplete-Cholesky variant, `THE FROBENIUS NORM IS     4.82D-01` (0.482). Registered
absolute tolerance: 5e-4. The value is computed by the shipped no-input driver from
`A - L*L^T` after the factorization; it is a shipped-reference artifact claim, not a
number read from the ACM article.

**Verdict:** `reproduced`. **Basis:** `patched` (verbatim extraction, no statement or
parameter changed). **Grade:** B.

| | Value |
|---|---|
| Paper / shipped reference | 4.82D-01 = 0.482 (tol_abs 5e-4) |
| Ours, pass 1 (gfortran -O2) | 0.482 — printed `4.82D-01` |
| Ours, pass 2 (gfortran -O0) | 0.482 — printed `4.82D-01` |
| Difference | 0.000 |

The driver's full stdout is byte-identical to the authors' output block in both passes,
apart from the `c*** output` marker line which belongs to the source file, not the printed
program output (`evidence/diff-pass1-vs-reference.txt`,
`evidence/diff-pass2-vs-reference.txt`). The same run prints 3.22D-01 for COLUMN and
1.10D+00 for ROW at that matrix, matching the other two lines of the shipped reference.

## G1: authors' artifact first

The archive gunzips to one 61669-byte source (sha256
`687942558386081f7d54610f9f98b582ac0f3307b41e50772c4251636ced36c5`). It contains the
program through line 1789, then the authors' expected-output text at lines 1790–1886.
Built as shipped with `gfortran -O2 -o as-is 740.f`, compilation fails with
`Error: Non-numeric character in statement label` at line 1791 (`TEST DRIVER PROGRAM:`),
because that text is not Fortran. A second attempt naming the file `740.src` fails at
link with `file format not recognized; treating as linker script`. Both failures are
kept in `evidence/original-attempt-build.txt` and
`evidence/original-attempt-2-build.txt`.

## Patch and why it changes no number

The build copies the verbatim line range 1:1789 of the same file into `src.f` — from the
ACM notice through the final `END` of the last subroutine, cutting only the embedded
output text. No statement, `DATA` value, comment or compiler flag changes the algorithm.
`tools/verify_sources.py` records three manifests: `pre` (the unpacked `740.f`), `mid`
(the build copy with the added `src.f`) and `post` (after `gfortran -O2 -o driver
src.f`); `record` certifies the extraction as kind `extraction`, with `pre` and `mid`
differing only by the added file and that file byte-equal to the kept range. The recipe
repeats the cut from the fetched archive bytes on every run.

## Exact command and environment

One command rebuilds and reruns everything:

```sh
bash reports/jones1995-incomplete-cholesky-740/recipe.sh
```

It prints one line `VALUE arrowhead-standard-fnorm 0.482`. All execution of the authors'
code happens through `tools/sandbox.sh` (read-only root, per-paper scratch on the spare
drive, no network except the fetch step, memory/CPU/time/disk caps). Fetch checks the
registered gzip sha256 `04d96e37307a71e4acebccbccd965ef4fdc803f678fbbc1e766c53d6854ca7a4`.
Compiler: GNU Fortran (conda-forge gcc 16.2.0-7) 16.2.0, installed by micromamba under
the sandbox scratch directory; host compiler version is in
`evidence/gfortran-version.txt`. Pass 1 builds with `gfortran -O2 -o driver src.f`; pass
2 rebuilds from a clean copy of the archive bytes with `gfortran -O0 -o driver src.f`.
Both drivers run with stdin closed and a 120-second timeout.

## Evidence

- `evidence/original-attempt-build.txt`, `evidence/original-attempt-2-build.txt` — G1 failures.
- `evidence/patch.txt`, `evidence/manifest.pre`, `evidence/manifest.mid`, `evidence/manifest.post`, `evidence/source-range.f`, `evidence/record.txt` — extraction proof.
- `evidence/build.txt`, `evidence/pass1-run.txt`, `evidence/pass2-run.txt`, `evidence/pass1-stdout.txt`, `evidence/pass2-stdout.txt` — build and both runs.
- `evidence/diff-*.txt` — identity of both outputs with the shipped reference and with each other.
- `evidence/reference/output-block.txt` — the shipped reference, sha256 `97627df254f6fe8200020de86160e387a71a0fa5d4055beb91b99de60082a922` (the registered hash of lines 1790–1886).
- `evidence/values.txt`, `evidence/recipe-run.txt` — the `VALUE` line and the full recipe trace.

The queue entry's cost estimate was under five minutes on one CPU; each pass completes in
well under a second, and the fetch/install step is the dominant cost.
