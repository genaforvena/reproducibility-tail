# Freund et al. IF-(0,1) MovieLens10M rank

**Verdict: blocked.** The final rank at the registered 1% relative gap remains unknown. The authors' Table 3 postprocessor uses the best lower bound across nine algorithms. The bounded IF-(0,1) run did not reach 1%, and its own lower bound cannot establish the paper's stopping point. Running the other algorithms would exceed the registered 45 CPU-minute estimate.

## Claim

Table 3 reports rank 79 for MovieLens10M with IF-(0,1) at relative gap 10^-2; the registered absolute tolerance is 0.5. The claim and tolerance were not changed. Our value: unknown.

## Attempts and evidence

The authors' original MovieLens runner first stopped because `movielens_10M.mat` is absent from the source repository. Their reader was then tried against the official GroupLens ratings data and stopped because Octave does not provide MATLAB's `lsqr`. The original logs are in `evidence/original-attempt.log` and `evidence/input-reader-octave.log`.

For diagnosis, `impl/lsqr.m` supplied the missing sparse least-squares routine and the authors' reader created the centered input. Its small 3x2 calibration and the large-data centering checks are recorded in `evidence/input-reader-lsqr.log`. The author repository was pinned to commit `a83bec2518bba31a4f35c14b38542ccd10bddf6f`; the GroupLens archive MD5 matched its published value and its SHA-256 was `813c411ccb6122564edfe752e7f80c4dcc5aa25fa94c93622f6877a7ba252862`.

The exact diagnostic command was:

```sh
SANDBOX_WALL_SECONDS=950 tools/sandbox.sh freund-grigas-mazumder2015-if01-movielens10m-rank -- /work/bin/micromamba run -p /work/octave octave --quiet --eval "addpath('/work','-begin'); addpath('/work/author-code/solver'); addpath('/work/author-code/experiments'); addpath('/work/author-code/experiments/paper-experiments'); cd('/work'); run_if01;"
```

The environment used micromamba 2.10.0 and conda-forge Octave 10.3.0 (`evidence/octave-lock.txt`). The sandbox had no network, read-only root, a 3 GiB memory cap, 200% CPU quota, and 950-second wall cap. The driver followed the authors' seed 345, 70/30 split, delta 2.5932, IF-(0,1) settings, and rank cutoff 10^-6. At the solver's own 800-second limit it reported iteration 143, rank 52, objective 0.268456950493, and relative gap 0.0890977938183 using the IF-(0,1) history lower bound. The complete log is `evidence/if01-run-800s.txt`. This is diagnostic only: the gap is not 10^-2 and the bound is not the cross-method bound used by Table 3.

The initial 780-second pass also ended at the sandbox cap (iteration 169) without final output; it is retained in `evidence/if01-run-timeout.log`. No further algorithms were started because the registered cost estimate is 45 CPU minutes and the failed preprocessing and two bounded solver passes consumed the available allowance. Reopen this claim if the other-method lower bounds can be established within that cap or if published evidence gives the exact stopping bound without rerunning them.
