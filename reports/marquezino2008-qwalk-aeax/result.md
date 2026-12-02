# Marquezino (2008) QWalk Figure 11 rerun

**Claim:** Figure 11(a), p. 17, shows the probability at x=28 after 20,000 steps for a Hadamard walk on a 100-site cycle as approximately 0.086. The registered absolute tolerance is 0.005. The queue claim and tolerance are unchanged.

## Verdict

- **Verdict:** `reproduced`
- **Basis:** `patched` (build-only). The documented build fails at link time; changing library order on the `make` command line builds the authors' unchanged sources.
- **Paper value:** 0.086 (approximate figure read-off)
- **Our value:** 0.08671086
- **Absolute difference:** 0.00071086, within 0.005.

## Attempts and clean runs

The original documented command, `cd src && make`, fails while linking `qw1d`: `original-build.log` records unresolved `cabs`, `sqrt` and `pow` references and `collect2: error: ld returned 1 exit status`. The static QWalk library is placed before `-lm` by the shipped Makefile.

The authors' sources build with `make LINK="-L../lib -lqwalk -lm"`. The successful recipe run then executes the authors' `examples/evencycle.in` as `../bin/qw1d evencycle.in`; the output table is `evidence/evencycle.dat`, and the recipe prints `VALUE QWalk 100-site cycle probability at x=28, T=20000 0.08671086` in `evidence/pass1-recipe.log`.

A second clean sandbox copy of the original unpacked tree was rebuilt with the same link-order override and run again. `evidence/clean-pass2.dat` reports `28 8.671086e-02`. This agrees with the recipe run. A second full recipe invocation was attempted, but Mendeley's public metadata endpoint returned repeated HTTP 502 responses before the build; that failed fetch is retained in `evidence/pass2-recipe.log`. The earlier successful fetch and the clean second run provide the two values; the temporary fetch outage did not alter the sources or observed result.

A scheduled clean replay was attempted at 2026-12-02 14:05:18 UTC with `python3 tools/replay.py --repo . --id marquezino2008-qwalk-aeax`. It exited 22 before printing a value because the registered Mendeley metadata endpoint again returned HTTP 502 on all six retries. The exact fetch output is retained in `evidence/replay-not-run-2026-12-02T140518Z.log`; this is not a clean replay, so G5 remains unverified. The next retry should follow evidence that the official artifact route has recovered.

## Build-only evidence

`tools/verify_sources.py record` classifies the workaround as `build-only`. It compared 74 source and build-configuration files. No file was modified, removed or added before the build, and the build tool changed none of those files. The archive SHA-256, added to the queue's artifact metadata from the Mendeley file-list evidence, is `b4ca0c21ede23169d665ce6ca14a4c884581f1314522da5fd24c7a1f6f278647` (172,064 bytes). The registered claim and tolerance did not change.

## Environment and command

Run `reports/marquezino2008-qwalk-aeax/recipe.sh`. It downloads the public Mendeley file metadata and archive, verifies the registered SHA-256, unpacks the authors' QWalk 1.2 sources, retains the original failed build, records the three source manifests, builds and runs only through `tools/sandbox.sh`, then prints the claimed `VALUE` line.

The sandbox compiler is GCC 13.3.0 (`Ubuntu 13.3.0-6ubuntu2~24.04.1`); GNU Make is 4.3. The build uses the authors' Makefile and source with the link order supplied through `LINK`. The example sets a Hadamard coin and maximum-spread state, a cycle lattice of 100 sites, 20,000 steps and zero decoherence. The generated seed is informational here: the coherent run has no random decoherence.

## Evidence

- `evidence/mendeley-filelist.json`, `archive-inspection.log` — Mendeley file ID, size, registered SHA-256 and archive listing.
- `evidence/paper-figure11.log` — paper excerpt for Figure 11(a).
- `evidence/original-build.log` — authors' documented build failure.
- `evidence/build.log` and `evidence/patch-record.log` — patched build and generated build-only record.
- `evidence/manifest.pre`, `manifest.mid`, `manifest.post` — source manifests around the build.
- `evidence/evencycle.dat`, `pass1-recipe.log` — first recipe output and parsed value.
- `evidence/clean-pass2.log`, `clean-pass2.dat` — independent clean second build and value.
- `evidence/pass2-recipe.log` — second recipe fetch failed with Mendeley HTTP 502 responses before any paper code ran.
- `evidence/replay-not-run-2026-12-02T140518Z.log` — scheduled clean replay fetch failed with six HTTP 502 responses before any paper code ran.
- `evidence/toolchain.txt` — compiler and Make versions.

The result would change if a fresh clean run produced a value outside replay precision or the registered tolerance, if the archive hash differed, or if the manifest comparison found a pre-build source change.
