# HFBRAD — Bennaceur and Dobaczewski (2005), 150Sn

**Verdict: reproduced** (basis `original`). The authors' unmodified HFBRAD source and bundled input reproduce the registered Table 5 energy within the fixed tolerance.

## Claim

The queue entry registers the 150Sn Dirichlet total binding energy from Section 8.1, Table 5: `-1131.863 MeV`, with absolute tolerance `0.0005 MeV` (half the final printed unit).

- Ours: `-1131.8630723 MeV` (`-O2`); second build: `-1131.8630724 MeV` (`-O0`).
- Difference from paper value: `0.0000723 MeV` for the recorded value.
- Basis: `original`; neither the code nor bundled input was changed.

## Artifact, environment and command

The public Mendeley wrapper was fetched in the network-enabled sandbox. Its SHA-256 is `f456b2aed515d38d42a61de0aaeea642d4a34e2c4eba69cc594d88760f47bb83` (40,739 bytes). The inner CPC archive matches the queue registration: `advm_v1_0.tar.gz`, 40,308 bytes, SHA-256 `df8f616aabe94a50b8bb87c4b6c3e05c796862ac713fd5f7252252f91b993626`. It contains `hfbrad.f90`, `hfb.input` and the reference `hfb.output`.

The sandbox did not include gfortran, so micromamba 2.10.0 and GNU Fortran 9.5.0 were installed during the fetch step. The micromamba archive hash, explicit environment lock and extracted source/input hashes are recorded in `evidence/fetch-and-toolchain.md` and `evidence/compiler-lock.txt`.

The exact build and run commands, both pass outputs and summaries, and the artifact comparison are in `evidence/original-attempt.md`, `evidence/pass1-stdout.txt`, `evidence/pass2-stdout.txt`, `evidence/pass1-summary.txt` and `evidence/pass2-summary.txt`. Each pass ran through `tools/sandbox.sh` with network disabled after setup. Pass 1 compiled with `x86_64-conda-linux-gnu-gfortran -O2`; pass 2 rebuilt with `-O0` in a separate run directory. The bundled reference reports `-1131.863146 MeV`; both runs agree with the registered paper value and differ from one another by `0.0000001 MeV`.

`bash reports/bennaceur2005-hfbrad-150sn/recipe.sh` rebuilds the pinned environment, fetches and verifies the registered archive, runs both original-code builds, checks them against the registered tolerance and prints one `VALUE` line.
