# Kong 2013 fixed-flow-cycle mean at f=100

## Claim

The registered claim is the mean sequence length in Figure 2 for complete nucleotide incorporation and 100 flow cycles: 296.6452, with absolute tolerance 0.00005. The probabilities are the Figure 1 fractions `1/3`, `1/11`, `100/231`, and `1/7`; complete incorporation is represented by `-A 1 -B 1 -C 1 -D 1`.

## Result

**Verdict: reproduced. Basis: original.** The author's C program printed a theoretical `Avg` of 296.645207, a difference of 0.000007 from the registered value. Its separate simulation over 1,000 reads printed 296.520000; that Monte Carlo statistic is not the claimed theoretical mean. Both complete program outputs were byte-identical across two runs with the program's built-in fixed seed (12345).

The source's theoretical value is calculated from its closed-form approximation. The paper describes that approximation in Eq. (15), while Figure 2 describes its mean as that of the exact distribution. The printed theoretical value nevertheless falls within the scout's pre-registered rounding tolerance. The registered claim and tolerance were not changed.

## Run and evidence

`recipe.sh` is the exact reproducible recipe. It fetches the author's source and the arXiv source archive in the network-enabled fetch sandbox, verifies their SHA256 hashes, then builds and runs the unmodified author's C code in the offline sandbox twice. The exact build command is `gcc -O2 -std=gnu89 sbs_ffcm_simul.c -lm -o sbs_ffcm_simul`. The exact run command is in `recipe.sh` and appears twice there.

The environment used GCC 13.3.0; see `evidence/gcc-version.txt`. Artifact hashes and copies are in `evidence/source-hashes.txt`, `evidence/sbs_ffcm_simul.c`, and `evidence/arxiv-1411.2548v1.tar.gz`. The two complete output files are `evidence/attempt1.output` and `evidence/attempt2.output`; each contains both the theoretical mean and the sampled simulation mean. `evidence/recipe-run.log` records fetch, hash verification, compilation warnings, and the final VALUE line. Scratch was `/mnt/mishe-scratch/reproducibility-tail/kong2013-sbs-ffcm-mean-f100` and will be removed after the report is committed.

The original artifact succeeded without source edits, so G1 passes and the basis is `original`. The identical paired runs pass G3. G2 is not applicable; G5 remains `na` until an independent scheduled replay; G6 is not applicable.
