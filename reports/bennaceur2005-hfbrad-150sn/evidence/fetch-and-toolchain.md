# Fetch and toolchain

Fetch command ran inside the network-enabled sandbox:

```sh
curl -fLsS --connect-timeout 20 --max-time 90 -o advm_v1_0.zip https://data.mendeley.com/public-api/zip/4vzsg8tbr6/download/1
```

The 40,739-byte wrapper ZIP had SHA-256 `f456b2aed515d38d42a61de0aaeea642d4a34e2c4eba69cc594d88760f47bb83`. It contains the 40,308-byte `advm_v1_0.tar.gz`, SHA-256 `df8f616aabe94a50b8bb87c4b6c3e05c796862ac713fd5f7252252f91b993626`, matching the queue registration. The tar lists exactly `hfbrad.f90`, `hfb.input` and `hfb.output`.

The sandbox image has no gfortran (`gfortran: not found`). In a `--fetch` sandbox step, micromamba 2.10.0 was fetched from `https://micro.mamba.pm/api/micromamba/linux-64/2.10.0`; its SHA-256 was `9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b`. It installed the explicit environment in `compiler-lock.txt` (19 package URLs, SHA-256 `a3ca8d8c82ac96d3be496b2d3c16f659d4b6b84128ca44ae7dae8924af08d2ab`). Compiler: GNU Fortran 9.5.0 (conda-forge gcc 9.5.0-19).

Hashes of authors' files after extraction:

```text
e8080d2b9eaf596cee10a05dcc8add3f9ec1764261db689545452a60fec36aef  hfbrad.f90 (163156 bytes)
95f8ed9f3df93eb22c6cc4102ec7d937a5e8410fe057458a1d9bb348b21c0cdc  hfb.input (304 bytes)
745f0e5d5c2ebf6babffac710a3152927f0647656a2b9711f5f28506177dca8d  hfb.output (10381 bytes)
```
