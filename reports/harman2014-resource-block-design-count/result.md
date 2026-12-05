# Reproduction result: Harman et al. (2014)

## Claim

Section 3.1 reports a best feasible exact design for 16 treatments with replication limits `(4,4,4,4,4,5,5,5,5,5,6,6,6,6,6,56)`. The preregistered claim is **65 blocks**, with absolute tolerance **0.5**. The stochastic seed was fixed in the queue entry as **20261205**, and the authors' search limit is **120 seconds**.

## Verdict

**Reproduced** — the authors' original MATLAB source returned `block_count=65`, matching the paper's value. Basis: **original**. The recipe returned 65 twice from clean per-paper scratch directories.

## Original attempt and command

The authors' `Example1b.m` and `Hugo.m` were fetched from the URLs in the queue entry and matched the preregistered SHA-256 hashes. No source was changed. The exact invocation inside the sandbox was:

```sh
/work/bin/micromamba run -p /work/octave-env octave --no-gui --quiet --eval \
  'addpath(genpath("/work/octave-env/share/octave/packages/statistics-1.8.2")); rng(20261205, "twister"); [phi,w]=Example1b(120); fprintf("VALUE block_count %.0f\n", sum(w));'
```

The run used GNU Octave 10.3.0 and octave-statistics 1.8.2 inside `tools/sandbox.sh`, with 3 GiB memory, a 200% CPU quota, no network during execution, and a 240-second outer wall cap. The authors' algorithm stopped at its 120-second limit. Each selected treatment pair is one block, so `sum(w)` is the registered block count. Octave warned that the first function in `Hugo.m` is named `HugoFinal`; it nevertheless resolved the call through the filename `Hugo` and completed successfully.

## Environment and evidence

The full conda-forge Linux 64-bit package lock is in `evidence/environment-linux-64.lock` (SHA-256 `d08f56b949d4df6db44891a8e9e1948cf0359e11ddeff6fd5719954d967d87de`). The pinned micromamba 2.10.0 binary SHA-256 is `701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd`. Source hashes, exact pins, and the reason the recipe adds the statistics package directory to Octave's runtime path are in `evidence/source-and-environment.md`.

The initial original-artifact log is `evidence/original-attempt.log`. The recipe's two clean runs and initial setup failures are retained in the adjacent evidence logs. A missing package registration and an incompatible first environment solve were setup failures; after correcting the environment, the unchanged authors' code returned the registered value. Paper scratch was removed after the runs.
