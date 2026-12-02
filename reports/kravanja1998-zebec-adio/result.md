# Kravanja et al. (1998), ZEBEC

## Claim

Section 5, Test Run Output 1, p. 233 reports the final approximate zero of the first-kind Bessel function `J_{-1.4}(z)`. The registered claim is its imaginary component, `1.118783284992136`, with absolute tolerance `1e-10`.

## Result

**Reproduced**, basis **patched** (verbatim extraction). The authors' default Test Run 1 produced `Z = (-0.000000000000055, 1.118783284992136)`, matching the paper's printed value exactly at the reported precision.

The official CPC/Mendeley archive was fetched inside the sandbox and checked against its registered SHA-256, `8f575438cafe6326b09924a687b5607e50f09d65dcfcd1813796665b79dd24dd` (86,048 compressed bytes). It decompresses to one fixed-form listing, `adio.f`, with four catalog lines before the source and four printed output blocks after it. The direct original compile failed on those non-code sections; its log is retained. The recipe extracts lines 5–6958 byte for byte, then builds and runs the authors' program. `tools/verify_sources.py record` proves the extraction and stores the range evidence.

Two separate recipe executions returned the same value and identical output SHA-256, `bd47e34d7761353ceebe80724e7338b1d8ea0a060ca2ac72259f5a42d1d32330`.

## Environment and command

- micromamba 2.10.0, conda-forge `gfortran_linux-64` 16.2.0
- Build: `/work/gfortran-env/bin/x86_64-conda-linux-gnu-gfortran -std=legacy -ffixed-form -ffixed-line-length-72 -o zebec zebec.f`
- Run: `./zebec` from the extracted source directory
- Exact rebuild and run command: `bash reports/kravanja1998-zebec-adio/recipe.sh`

Evidence, including both direct compile failures, the run output, source manifests and extraction record, is listed in `result.json`.
