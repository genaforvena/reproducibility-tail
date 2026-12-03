# Original attempt

Command, executed inside `tools/sandbox.sh` with network disabled after the fetch and toolchain install:

```sh
/work/fortran/bin/x86_64-conda-linux-gnu-gfortran -O2 /work/source/hfbrad.f90 -o hfbrad
./hfbrad
```

Working directory was the freshly extracted artifact containing its unmodified `hfb.input`. Build and run both exited 0. The output was captured in `pass1-stdout.txt`; its final reported energy is `Etot = -1131.863072`. The generated summary `pass1-summary.txt` contains the full value `-1131.8630723`.

The second pass used a fresh run directory and an unmodified source rebuild with `-O0`; see `pass2-stdout.txt` and `pass2-summary.txt`. It reported `-1131.8630724`. The bundled `hfb.output` reports `-1131.863146` in its final summary line. Its whole-file hash is in `fetch-and-toolchain.md`; only the excerpt is recorded here to avoid copying the artifact into the report:

```text
E/A = -7.545754 ... Etot = -1131.863146
```

Both produced values are within the registered absolute tolerance `0.0005 MeV` of the paper value `-1131.863`; their difference is `0.0000001 MeV`.
