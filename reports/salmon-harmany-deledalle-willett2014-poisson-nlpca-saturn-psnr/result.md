# Rerun result: Salmon et al. Saturn Poisson NLPCA

## Verdict

**Blocked.** The author's Saturn demo was fetched and attempted in the sandbox, but the Octave process terminated by signal 15 before producing a value. The cause is unknown. This is not a numerical mismatch, and `ours` remains null.

## Claim

The frozen queue claim is Table 2, Saturn column, peak 0.1, NLPCA row: PSNR 20.4 dB, absolute tolerance 0.005, registered seed 1. The queue entry was last committed in `85dfbc10fd3fb32c7ce46a514b42bb8a2ab8a524`.

The archive SHA-256 `71b76e110edeba56da0e3344f7b7bdb74dbe07e1dc8ccf82213168d725c781f5` matches the registration. The packaged `DEMO_NLPCA.m` sets `peak=0.1` and `rng(sd)` with `sd=1`; it invokes the author's Poisson NLPCA path on `data/saturn.tif`. The README refers to `DEMO_NLMPCA_online.m`, which is absent from this archive. Archive listing and hash are recorded in `evidence/archive-provenance.txt`.

## Attempts and environment

The original attempt was the unmodified `DEMO_NLPCA.m` run with GNU Octave 10.3.0 installed from conda-forge by micromamba. Octave initially had an empty search path when invoked directly; later runs used `micromamba run -p /work/octave`, which correctly loaded the Octave runtime. The demo still terminated by signal 15 before printing timing, PSNR, or a `VALUE` line. Four attempt logs are retained under `evidence/`. The cause is unknown and no output is interpreted as a numerical result.

Exact attempt command inside the network-disabled sandbox:

```sh
timeout 300 /work/bin/micromamba run -p /work/octave octave --no-gui --quiet --eval 'cd("/work/unpacked"); run("DEMO_NLPCA.m");'
```

Recipe: `bash reports/salmon-harmany-deledalle-willett2014-poisson-nlpca-saturn-psnr/recipe.sh`. It fetches and verifies the registered archive, provisions Octave in the fetch step, and attempts the demo inside `tools/sandbox.sh`. The recipe emits no `VALUE` line while this failure persists.

## Gates

- G1: pass — the original archive was attempted first and its failed logs are preserved.
- G2: not applicable — no implementation or source patch was made.
- G3: fail — the recipe has not produced a value twice; the recorded attempt terminates before output.
- G5 and G6: not applicable to this blocked result.

The next useful action is to diagnose why the sandboxed Octave process receives signal 15, then rerun the unchanged demo. Change this disposition only when a sandbox run reaches an observed numeric result or identifies a concrete claim mismatch.
