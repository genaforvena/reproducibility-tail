# chakerian-holmes2012-bhv-snn-distance: Ori-to-SNN BHV distance

**Verdict: blocked.** No claim value was produced. The registered value and tolerance remain unchanged.

## Claim

The registered claim is the rounded BHV geodesic distance in Table 2, row Ori., column SNN: 22, with absolute tolerance 0.5. The queue entry is unchanged.

## Original artifact attempt

The registered CRAN source archive was fetched in the sandbox and its SHA-256 matched the queue entry. It contains the authors' `distory` 1.4 R package and its C++ implementation, but no claim-specific tree inputs or driver. The article supplement was attempted from PMC and Europe PMC in sandbox fetch steps: PMC returned a 21,491-byte HTML verification page rather than the named tar archive, Europe PMC returned HTTP 403, and the specific NCBI OA-package endpoint returned HTTP 404.

Host R was absent, so a conda-forge R 4.2.3 / ape 5.8 environment was created in scratch. The authors' package installation was attempted, but compilation failed because `x86_64-conda-linux-gnu-c++` was not on PATH. The toolchain packages were present in the environment; this invocation failure is recoverable and does not test the claimed number. No result or replay recipe is available while the claim-specific trees remain unavailable and scratch headroom is below 1 GiB over the plant floor.

## Evidence and next action

- `evidence/original-attempt-2026-12-13.log`: exact archive hash, source inspection, both supplement fetch outcomes, toolchain versions, install command and failure.
- `claimed`: claim registration time.

Next action: on a fresh GREEN disk-floor wake with enough headroom to hold an R environment, retry the supplement fetch and install using the environment's `bin` on PATH. If the supplement remains inaccessible, check another public mirror of this paper's published data; do not infer or tune the two trees from the target value. Keep `ours` null until the registered pair can be reconstructed from published inputs.
