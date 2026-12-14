# Perkins, Simon, and Tygert (2012): Euclidean GOF quadrature nodes

**Verdict: blocked.** No value was produced. The exact adaptive-quadrature node count is not identifiable from the paper's specification.

## Claim

The registered claim is the Example 1 maximum `q0` node count, 230, with exact tolerance, from Section 6.1 and Table 1. It is unchanged from `queue/perkins2012-euclidean-gof-qnodes.json` at queue commit `60c8f6587c080046942257f2f996c3ea939a68aa`.

## Original artifact attempt

The arXiv v1 source was fetched in the sandbox. Its SHA-256 is `9a75c0c417c1d040cfbc312b79f133646826883f56f8b1b9527d742e95ccd6b9`. The archive contains `all.ps`, `arxiv.tex`, `arxiv.bbl`, `imsart.cls`, and `imsart.sty`; no Fortran source or executable is present. See `evidence/original-attempt.log` and `evidence/claim-spec-check.log`.

Exact fetch/inspection command: `tools/sandbox.sh --fetch perkins2012-euclidean-gof-qnodes -- bash -lc 'set -e; curl -fL --retry 2 https://arxiv.org/src/1206.6378v1 -o /work/source.tar.gz; sha256sum /work/source.tar.gz; tar -tzf /work/source.tar.gz; mkdir -p /work/source; tar -xzf /work/source.tar.gz -C /work/source'`. No research computation was run because the registered node-count policy is under-specified.

## What is missing

The paper recommends adaptive Gaussian quadrature and says 10 and 21 are good choices for the lowest orders for double-precision accuracy (`arxiv.tex` lines 417–421). It does not specify the error target, interval subdivision, or stopping rule. Those choices determine how many nodes an adaptive method uses, so a new implementation cannot establish that its maximum equals the reported 230. The paper also says the authors used Fortran 77 (lines 916–930), but provides no source in the fetched archive. No value or friendlier tolerance was guessed.

The bounded next action is for the scout to register a value defined independently of an unspecified quadrature policy, or provide an identifiable author implementation and version. Until then this claim remains unmeasured.
