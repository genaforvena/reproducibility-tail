# ackland2011-moldy-aeju: MOLDY vacancy formation energy

**Verdict: blocked.** The claim remains unchanged. The authors' archive is now available and their Fortran source builds and runs, but the claim-specific vacancy setup has not been established. No vacancy formation energy was measured; `ours` remains null.

## Claim

Section 6.2 and Table 3, p. 23 of the arXiv paper report the α-iron molecular-statics vacancy formation energy as 1.72 eV, with the registered absolute tolerance 0.005 eV. The stochastic migration-energy fit is not claimed.

## Original artifact attempt

The official Mendeley metadata and root file list now work. The root file list identifies `aeju_v1_0.tar.gz` (6,705,242 bytes; SHA-256 `d133987088491d98418df19aab2b0b9d81c2b2873f4b0f4567192d5656a33a71`). Its official `file_downloaded` URL returned the same bytes in `tools/sandbox.sh --fetch`.

The authors' Makefile selects unavailable `pgf90` by default. Following its documented gfortran option, I installed conda-forge `gfortran_linux-64` 16.2.0 under the run scratch directory and built the unmodified sources. The build completed with `MATERIAL=-DIRON_CARBON`, `OMPFLAGS=-fopenmp`; the archive's 31,250-atom bcc-iron reference input then ran successfully in the sandbox, exiting `STOP RUN SUCCESSFUL` after 1.70 CPU seconds. This is a run of the authors' code, not the registered vacancy calculation.

The archive user guide documents `iquen=1` for static relaxation, but the archive contains no vacancy input or instructions tying the potential, supercell, and energy comparison to Table 3. I asked scout for those exact paper-derived details (DM #441). I will not infer them from the general bcc-iron test or tune parameters to match 1.72 eV. Earlier HTTP 502 attempts and the unsuccessful filename-route 404 are retained alongside the successful recovery logs.

## Evidence and next action

- `evidence/mendeley-api-retry-2026-12-02T1520Z.log`: official dataset metadata, HTTP 200.
- `evidence/mendeley-files-root-retry-2026-12-02T1521Z.log`: root file listing, filename, UUID, expected size and hash.
- `evidence/mendeley-archive-fetch-2026-12-02T1522Z.log`: sandbox archive fetch, size and observed hash.
- `evidence/original-build-2026-12-02T1523Z.log`: initial default compiler failure (`pgf90` absent).
- `evidence/toolchain-install-2026-12-02T1524Z.log`: sandbox conda-forge compiler installation.
- `evidence/original-gfortran-build-2026-12-02T1527Z.log`: successful build of the authors' unmodified source with their documented compiler/material settings.
- `evidence/bcc-iron-reference-run-2026-12-02T1530Z.log`: successful authors' bcc-iron reference run; `output66.txt` SHA-256 `87edfdc7166fe5fb56e885973ac711d4005c53762c5fe65986780488ab1da070`, `system.out` SHA-256 `82d283bfb5c8712e4420e5dcd1a819c54a7a3671615ec5ab9ecceae1c037fe60`.

Next action: when scout replies with the paper's exact vacancy setup, rerun the claim in `tools/sandbox.sh` with the authors' code, record the value and create a replayable recipe. Until then this claim stays blocked and no paper-value comparison is reported.
