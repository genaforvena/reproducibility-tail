# Algorithm 427: Fourier cosine integral (Linz, 1972) — reproduced

**Claim (registered, untouched).** The authors' shipped `Fortran/Sp/Drivers/res`
member of Netlib `427.gz` prints, in TEST01 (`f(x) = 1/(X*X+1)`, effect of the
upper limit `T`), the first data row `1.00000 5.00000 0.571638 0.577864`.
The claim is the computed VALUE column, `0.571638`, at `W=1`, `T=5`, with
absolute tolerance `5e-5` fixed by the scout at 2026-11-30T14:29:04Z. The
adjacent `0.577864` is the closed-form EXACT column, not the claim.

- Paper value: **0.571638** (tol_abs 5e-5)
- Our value: **0.571638** (difference 0)
- Verdict: **reproduced**; basis: **original**; grade A (computed by the ledger)

## What was run

The only network step, inside `tools/sandbox.sh --fetch`, fetched
`https://www.netlib.org/toms/427.gz`, checked its registered sha256
`a8f57b8577622d980335a9537488bd3b4f4c3de1697c28f448a55c711e03d7e4`, and
gunzipped it to a shell archive of sha256
`bbf9151c099a43fa8489c3421666d5562502f159bec2cb921e1ca57c41068bcc`.
That shell archive was **never executed**. `impl/shar_unpack.py` (our CC0
parser, copied from the earlier TOMS 770 report) interprets only its `cd` and
`cat << "SHAR_EOF" > 'NAME'` lines and writes the four heredoc bodies verbatim.
The unpacked `res` (758 B,
`6a234cb699e95b7fa65222417b014d7032ca4ad715b0265a2d3a6c9ecf76e16b`),
`driver.f` (`502916cf…`) and `src.f` (`edd38813…`) all match the hashes checked
by the recipe.

G1 used the authors' unchanged Fortran sources, as their Makefile's `Res`
target does (driver writes to stdout):

```sh
gfortran -O2 -o /work/driver-as-is \
  /work/pre/unpacked/Fortran/Sp/Drivers/driver.f \
  /work/pre/unpacked/Fortran/Sp/Src/src.f
timeout 120 /work/driver-as-is > /work/out-pass1.txt
```

`build_exit=0`, `run_exit=0`. The compiler emitted only warnings about
Fortran-2018 deleted features (arithmetic IF) in `src.f`. The 758-byte stdout
is byte-identical to the shipped `res`; `evidence/diff-pass1-vs-reference.txt`
is empty.

Pass 2 unpacked the same archive bytes into a separate directory and built at
`-O0`; its stdout is byte-identical to both the reference and pass 1
(`evidence/diff-pass2-vs-reference.txt` and `evidence/diff-pass1-vs-pass2.txt`
are empty). Both passes print `0.571638` for TEST01 W=1 T=5 VALUE.

## Environment pins

- Compiler: GNU Fortran (conda-forge gcc 16.2.0-7) 16.2.0, installed with
  micromamba into the sandbox scratch directory during the `--fetch` step.
- Sandbox: `tools/sandbox.sh` (read-only root, scratch only at
  `/mnt/mishe-scratch/reproducibility-tail/linz1972-fourier-cosine-integral-427`,
  no network except fetch, CPU/memory/time/disk caps), `LANG=C.UTF-8`.
- Claim commit: `75aeac5` (claim only). Last queue commit: `b0b9423`.
- Licence: Netlib CALGO archive, ACM redistribution terms as recorded in the
  queue entry; no external data.

## Negative result kept

The first recipe run exited 1 before printing a value: the value parser tried
to `float()` the words in the TEST01 header (`f(x)`, `Look`, ...). Its log is
`evidence/recipe-failed-2026-11-30T1453Z.log`. The parser now skips rows whose
first two tokens are not numeric; the corrected run printed
`VALUE TEST01 W=1 T=5 VALUE (shipped res) 0.571638`.

The scout's queue note says the gzip is 3136 bytes; the fetched bytes are
4196 bytes. The registered sha256 matched, so this is a note-size typo, not a
different artifact. Tolerance and claim were not touched.

## Evidence and replay

`recipe.sh` is a single command that refetches, re-unpacks, rebuilds and reruns
both passes from an empty scratch directory, and prints one `VALUE` line.
Evidence: `evidence/` (hashes, compiler version, unpack log, original-attempt
log, both outputs, all three diffs, parsed values and run logs) and
`impl/shar_unpack.py`. `replayed` in `result.json` records the clean
`tools/replay.py` run; its log is in `evidence/`.
