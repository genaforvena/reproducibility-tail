# Caimo & Gollini (2015): Bergm Chain 1 Dolphin edges

## Claim

Section 1.5.1 reports Chain 1 posterior mean for the edges coefficient as `-2.3512134`. The registered tolerance is absolute `0.1`, with seed 1 and the paper's 1,200 main iterations, 3,000 auxiliary iterations, and nine chains. The queue claim and tolerance were not changed.

## Result

The two corrected clean runs both printed `-2.2896716395740588`. The absolute difference from the paper is `0.0615417604259412`, so this value is reproduced within the registered tolerance. The result basis is **patched**: the archived Bergm and ergm packages were installed unchanged, while a data conversion helper replaced the paper's timed-out UCI data-loading URL with the Newman archive's canonical Dolphin graph.

## Conditions and limits

The author's original Section 1.5.1 command was tried first in the sandbox; loading `http://moreno.ss.uci.edu/dolphins.dat` timed out. The fallback archive has 62 vertices, 159 unique undirected edges, 95 triangles, and degree range 1–12, consistent with published canonical graph metadata. Its adjacency bytes could not be compared with the unavailable UCI file, so this is evidence under the Newman copy and does not establish exact identity with the paper's input bytes.

Dependency fetching and package installation ran with network access in a `tools/sandbox.sh --fetch` step. Graph conversion and both full model runs occurred in separate network-disabled sandbox invocations. The two early diagnostic outputs from a network-enabled recipe are preserved but excluded from the result.

## Rebuild and evidence

Run `bash reports/caimo2015-bergm-dolphins-chain1-edges/recipe.sh`. It rebuilds from `evidence/environment-explicit.txt` and prints the required `VALUE` line. The paper's own artifact is Bergm 3.0.1 (SHA-256 `82c279e7395d3e4213874e8c9752fbf707b7ba476f09541bb75623f7d4c5fdd9`); environment pins and actual versions are recorded in `evidence/resolved-explicit.txt`, `evidence/environment-versions.txt`, and `evidence/micromamba-version.txt`. Original failure, two valid full-run logs, wrapper logs, source archives, data archive and converted edge list are under `evidence/`.
