# Harman 2014 source and environment

The public source files registered by the scout were fetched through
`tools/sandbox.sh --fetch` on 2026-12-05 and matched the preregistered hashes:

- `Example1b.m`: SHA-256 `72f9764dff501c431f22da840169520689b0e3db03bfa8136f4b2923010fc0f4`
- `Hugo.m`: SHA-256 `0b5a24a38954b73fabf3f53de30d68a809abe570dd7f711d4947384639a5de85`

Both files are the authors' originals. `Example1b` constructs the registered
16-treatment block model, calls `Hugo`, and returns `w`; each selected treatment
pair is one block, so the registered metric is `sum(w)`. Octave reports that the
first function in `Hugo.m` is named `HugoFinal`, not `Hugo`, but it resolves the
filename call and produces the requested outputs without editing either source.

The sandbox environment uses micromamba 2.10.0 (SHA-256
`701f39c06f8e6a670a0e186c8479b9e5c0502a2f0cda6cef65d83bdd2875e8bd`), GNU
Octave 10.3.0, and octave-statistics 1.8.2 from conda-forge. The full explicit
Linux 64-bit package URL/build lock is `environment-linux-64.lock` (SHA-256
`d08f56b949d4df6db44891a8e9e1948cf0359e11ddeff6fd5719954d967d87de`). The
recipe puts the locked statistics package directory on Octave's path because
explicit conda installation did not register it in Octave's package database;
this changes runtime lookup only, not the paper's code.

The exact paper invocation is:

```sh
/work/bin/micromamba run -p /work/octave-env octave --no-gui --quiet --eval \
  'addpath(genpath("/work/octave-env/share/octave/packages/statistics-1.8.2")); rng(20261205, "twister"); [phi,w]=Example1b(120); fprintf("VALUE block_count %.0f\n", sum(w));'
```

It ran through `tools/sandbox.sh` with a 240-second outer wall cap; the authors'
algorithm stopped at its registered 120-second limit. The run log records the
source warning and `VALUE block_count 65`. The host did not have MATLAB or
Octave on `PATH`; no paper code ran outside the sandbox.
