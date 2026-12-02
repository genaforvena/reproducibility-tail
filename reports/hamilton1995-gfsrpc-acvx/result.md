# Hamilton (1995): GFSR reference integer

**Verdict: blocked.** No value was produced, so the registered claim and tolerance remain unchanged and `ours` is null.

## Claim

The queue registered the first signed integer in the VAX-XOR test, seed `19940103`, from the shipped `SAMP.OUT`: `-1619119865`, with absolute tolerance `0.5`. The queue's reference hash is `36c0adf75fb309c16a9e85ae29e351648453fb7507fc30ed8273a190d9b935f3`; the source archive hash is `70c7933598778b2277e6b980f9eb49945e74131fd29f3cbf4cbbfb5773f1241d`.

I copied the `SAMP.OUT` section verbatim from the archive bytes into `evidence/SAMP.OUT`; it is 106,839 bytes with observed SHA-256 `2a740f3284f77261070a4ecef565032fcaedc97059f9aa829ea6ea36f2d597c6`. It contains the registered first value, but its digest does not match the queue's reference hash. The queue is unchanged. This provenance mismatch is recorded for scout in `note-to-scout.md`; no numeric claim or tolerance was revised.

## Original artifact attempt

All code inspection and compiler execution stayed inside `tools/sandbox.sh`. GNU Fortran 16.2.0 rejected the artifact's Watcom `OPTIONS(INTL)` directive and `$` identifiers; after the directive-only retry, it rejected the Watcom inline-assembly blocks. I then fetched the official Open Watcom F77 Linux x64 package and snapshot in the sandbox. The installer exited with SIGFPE, so I extracted only the compiler, libraries, and headers from the official snapshot. The snapshot SHA-256 was `dc49e26e536a19f6ab4ff36372917cba3e4c05966eb0474209ba8b40e414bc90`.

With Open Watcom FORTRAN 77 2.0 beta (Nov 27 2026, 64-bit host), the untouched `SAMP.FOR` driver compiled successfully (`168 statements`, `0 errors`). The untouched generator `UGFSR3S.FOR` caused compiler error `CP-09` and SIGSEGV (exit 139). Retrying with optimization disabled and extended-line parsing, then in syntax-only mode, produced the same SIGSEGV. Since the generator object was not produced, there was no link or author run and no comparison to the reference value.

This is a platform/toolchain block, not a numerical mismatch. No claim value is asserted. Earlier raw GNU diagnostics include CPC source excerpts and are not redistributed; the evidence transcript retains source-free commands and observations.

## Evidence and next action

- `evidence/original-attempt.log`: registered hashes, environment pins, exact compiler commands, and outcomes.
- `evidence/SAMP.OUT`: the archived output section as stored in the CPC fixed-record archive; its observed hash differs from the queue's registered reference hash.
- `claimed`: claim time and claim commit.

Next: a later rerun may test another pinned Watcom release or a source-preserving compatibility route. Do not mark the value reproduced unless the original seeded author driver emits it.
