# QUADPACK 691 DQXGS integral estimate

- **Claim:** DQXGS estimates the integral of `sqrt(x/(1-x))*log(x)` on `(0,1)` at `RTOL=1e-13` and `ATOL=1e-20`; the authors' driver prints the exact integral as `-0.606789763508705`. Registered tolerance: `1e-12` absolute.
- **Our value:** `-0.606788530248796` in GNU Fortran 16.2.0 and 12.4.0; both runs report `IER=4`.
- **Verdict:** not reproduced. Could not reproduce the registered value under these conditions; the absolute difference is `1.233259909e-6`, outside tolerance. This is a numerical discrepancy for the claimed DQXGS call. Other quadrature routines in the driver match the exact integral, but they are not the registered claim.
- **Basis:** patched by verbatim extraction only. The archive concatenates its README, double-precision code and single-precision code, including two main programs. Direct compilation fails; the archive documents double-precision lines 88–2439, copied unchanged to `dtest.f`. The extraction proof and archive hash are recorded in `result.json` and `evidence/`.

## Run and evidence

The repeatable command is `reports/piessens1991-quadpack-691/recipe.sh`. It fetches and verifies `691.gz`, installs GNU Fortran 16.2.0 and 12.4.0 in the sandbox, compiles the authors' extracted DTEST source with `-std=legacy`, and runs both environments. The recipe prints one `VALUE` line for the registered claim after confirming both runs agree. The failed direct compile, compiler versions, full outputs, shipped DTEST reference block and extraction manifests are in `evidence/`.
