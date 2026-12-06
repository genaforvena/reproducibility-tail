# Caimo Bergm preparation and run evidence

## Registered author artifact and paper

- Bergm 3.0.1 was fetched in the sandbox from `https://cran.r-project.org/src/contrib/Archive/Bergm/Bergm_3.0.1.tar.gz`; SHA-256 `82c279e7395d3e4213874e8c9752fbf707b7ba476f09541bb75623f7d4c5fdd9` matches the queue registration. The linked preprint hash is `9cd0d663582d22ef9c1acd150d5d261f46456ccd286d8c3df6f9a37fa9ab83bd`.
- Section 1.5.1 specifies `y ~ edges + gwnsp(.6, fixed=TRUE) + gwesp(.6, fixed=TRUE)`, `main.iters=1200`, `aux.iters=3000`, `nchains=9`, and `bergm.output(post, lag=200)`. Chain 1's edges posterior mean is `-2.3512134`.
- The paper's original data URL `http://moreno.ss.uci.edu/dolphins.dat` timed out inside the sandbox over HTTP (R timeout 10 seconds) and HTTPS (`curl --max-time 15`). The failed original run is preserved in `original-attempt.log`.

## Data fallback

- KONECT metadata identifies the Lusseau Dolphin network's data source as Mark Newman's archive. `https://www-personal.umich.edu/~mejn/netdata/dolphins.zip` was fetched in the sandbox; archive SHA-256 is `42ad752c1711f2e9ab625aef0fb123463523a2590825b546b02ecac23735aa4c`.
- Its GML has 62 vertices, 159 unique undirected edges, 95 triangles, and degree range 1–12, matching the canonical graph metadata. Exact adjacency bytes could not be compared to the unavailable UCI file. The report therefore identifies the fallback explicitly; the value is evidence under this canonical graph copy, not proof that the unavailable URL had identical bytes.
- `impl/prepare_dolphins.py` converts the GML identifiers to the two-column edge list expected by the Section 1.5.1 model. The resulting input bytes are in `dolphins-edges.tsv`.

## Environment and sandbox

- `environment-explicit.txt` pins the conda-forge Linux 64 environment; micromamba is 2.10.0. The archive install replaces conda's ergm 4.12.0 with archived ergm 3.5.1, then installs Bergm 3.0.1 unchanged. Exact observed R package versions are in `environment-versions.txt`; the complete explicit package list is in `resolved-explicit.txt`.
- The recipe fetches packages and creates the environment during `tools/sandbox.sh --fetch`. Data conversion and the paper's `run.R` execute in a separate `tools/sandbox.sh` invocation with networking disabled. Two earlier diagnostic outputs were produced before this network boundary was corrected; they are retained as `diagnostic-networked-pass1.log` and `diagnostic-networked-pass2.log` and are not counted as gate evidence.
- The shortened smoke invocation (2 main and 1 auxiliary iteration) was diagnostic only. Full registered passes are stored in `pass1-full-run.log` and `full-run.log`, with their wrapper logs in `pass1-recipe-run.log` and `recipe-run.log`.

## Claim output

Full registered invocation: `MAIN_ITERS=1200 AUX_ITERS=3000 /work/bin/micromamba run -p /work/r-env Rscript /work/run.R`, inside the network-disabled sandbox. Both corrected clean passes printed `VALUE dolphins_chain1_edges_mean_seed_1 -2.2896716395740588`. Difference from the paper is 0.0615417604, within the registered absolute tolerance 0.1.
