# Rerun result: Sabato and Molkaraie 2-D (1,∞)-RLL capacity at width 300

**Verdict: blocked.** The registered claim is the parent-to-child GBP estimate `C(300,300)=0.5884`, with absolute tolerance `5e-5`. I did not compute a value. The claim and tolerance remain unchanged.

**Why blocked:** the official arXiv source archive contains the manuscript and figure PDFs but no executable author code. The article specifies the 2×2 basic regions, the region graph and counting numbers, and the region-based free energy. It says to pass messages until convergence but does not state the parent-to-child message equations, initialization, message schedule, or convergence tolerance in the fetched artifact. These choices define the computation at the registered numerical tolerance, so inventing them would not be a faithful rerun.

**Basis:** `reimplemented` was the only possible route after the original artifact proved absent. The attempt stopped before implementation because the method description is incomplete for this registered numeric target. No paper code ran. The exact paper source archive is retained at `evidence/arxiv-1101.3214v2-source.tar.gz` (SHA-256 `c0e75b6ee13dd8b7c8f65760a42ad070855d551a246e90c2be274eacce3d41cc`). It contains `journalSM2011Arxiv.tex`, `rllfactorgraph.pdf`, and the listed plot PDFs. Source excerpts and the original sandbox fetch are in `evidence/source-inspection.txt` and `evidence/original-attempt.log`.

**Original-artifact command:** `tools/sandbox.sh --fetch sabato2012-gbp-rll-capacity-300 -- bash -lc 'cd /work && curl -fL --retry 2 -o sabato-src.tar.gz https://arxiv.org/src/1101.3214v2 && sha256sum sabato-src.tar.gz && tar -tzf sabato-src.tar.gz'`. The sandbox wrapper uses read-only root, network only for this fetch step, `/work` scratch, and the caps in `tools/sandbox.sh` (3 GiB memory, 200% CPU, 3600 seconds by default). No environment dependencies were installed.

**Queue pin:** `9eb6823d3b84460f1ab01b633fca690ae82ce698`. The blocked recipe re-fetches and verifies the registered source archive, lists its contents, and emits no `VALUE` because no value was computed.
