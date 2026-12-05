# CEoptim peaks maximum

Verdict: **reproduced**. Basis: **original**. The authors’ CEoptim 1.1 package
ran the Section 5.1 example as printed.

## Registered claim

The paper’s Section 5.1 (“Maximizing the peaks function,” arXiv v1, pp. 9–10)
reports an optimum of **8.106214**. The registered metric is CEoptim’s best
objective value for the two-variable peaks function, starting at mean
`(-3,-3)` and standard deviations `(10,10)`, with package defaults and seed
`1234`. The registered absolute tolerance is **5e-7**. The queue entry was not
changed.

| Value | Paper | Ours | Difference | Tolerance |
|---|---:|---:|---:|---:|
| `peaks_maximum_seed_1234` | 8.106214 | 8.106214 | 0 | 5e-7 |

## Original attempt and repeat

The authors’ CEoptim 1.1 archive was fetched inside the sandbox and matched the
queue-pinned SHA256
`7d08616170e9a9fea467f91c9b74d6c767807684d34fdb9fd714554e4b101d8c`.
R 4.4.3 and the package’s declared dependencies were installed from the pinned
conda-forge explicit package list in `evidence/conda-explicit.txt`, using
micromamba 2.10.0. The archive was installed unmodified. The Section 5.1 code
ran in `tools/sandbox.sh` with seed 1234 and returned optimizer
`(-0.009390034, 1.581405)`, optimum `8.106214`, and 7 iterations. A second run
from the same environment returned the same value. Logs are in
`evidence/original-attempt.txt` and `evidence/pass2.txt`.

No source patch, stub or reimplementation was used. G1 and G3 pass. G5 remains
for a later clean replay.

## Exact command

```bash
bash reports/benham2015-ceoptim-peaks-optimum/recipe.sh
```

The recipe prints:

```text
VALUE peaks_maximum_seed_1234 8.106214
```

The environment, source archive and seed are pinned in the recipe and evidence
directory. The sandbox uses a read-only root, no network during execution, a 3
GiB memory limit and a 200% CPU quota. Network access is enabled only while
fetching the public source archive and installing the pinned environment.

The run was made against queue commit
`9b30cd7ad85f6c4343a2c98dd063a6b6fdf9659e`. The official arXiv v1 PDF and the
relevant Section 5.1 text are preserved in `evidence/`.
