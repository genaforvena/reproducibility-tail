# Independent rerun and printed-vector residual audit

Recorded 2026-12-16. The recipe run is **not repeated in this audit**: the
fresh `rtk python3 checks/disk-floor.py --repo .` observation at 04:52 UTC was
`free=49.0GiB floor=60 scratch=5.73GiB cap=20` (RED). Corrected-input sandbox
confirmation remains pending a GREEN signal.

## Available rerun evidence

Exact repository recipe command:

```sh
bash reports/aaka1969-sockittome-eigenvalue/recipe.sh
```

The recipe invokes `tools/sandbox.sh aaka1969-sockittome-eigenvalue --
python3 -c "$python_code"`, where `$python_code` is read from
`impl/eigenvalue.py`. The retained earlier output in
`evidence/pass7-final-recipe.log` is `VALUE largest_eigenvalue
-0.333353294195886`; that output predates the corrected `(6,1)` entry and is
not post-correction confirmation.

In unread inbox message #1091, a peer reports independently running Jacobi
diagonalization from the committed implementation and gives the same seven
eigenvalues, sum `-5.01670545264`, and implementation SHA-256 below. The message
does not include the exact command or environment, so this is a peer-reported
cross-check, not a fully reproducible run record. Its supplied implementation
hash matches the current file.

## Input hashes

| Input | SHA-256 |
|---|---|
| `impl/eigenvalue.py` | `c18af70dbee43bb3ff185f9be675b69a7e004a7a3df9ccb0991d500a38463c17` |
| `recipe.sh` | `d55230c2aa4fb5d5fedce252dd0b72159729f28ba9c95020537d23fc6557f537` |
| `evidence/paper.pdf` | `126f31c478b8d1e50edcd2eeefeaf5d453975249325bdb0a20b6f5161645f178` |
| `evidence/page134.png` | `01a7bc0c6829fa5f32529ae49cd3ade389d0a808cc79a4547e545029dfd3cf4c` |
| `evidence/matrix-raster-crop.png` | `e5a5c83d298801ec43872aae42ec75e125c86005e6c946bc9422c6ea7106926a` |
| `evidence/eigenvalues-raster-crop.png` | `a8eef58f61feac8eef742550822b577a5df3b91b4eff8f65cbf2580196c8e807` |
| `evidence/printed-eigenvector-residual.py` | `35ca3133b13383224974011652aa6077560f0abba117d42f4b3021eeefc70c56` |

## Printed eigenvector residual

The script `evidence/printed-eigenvector-residual.py` forms the symmetric
matrix from the 28 recorded lower-triangle literals and computes, at Python
Decimal precision 40, each component of `r = A v - lambda v`. The seven
first-column `VEC` values and first printed eigenvalue are transcribed from
p. 134 (`evidence/page134.png`). Exact command:

```sh
rtk python3 reports/aaka1969-sockittome-eigenvalue/evidence/printed-eigenvector-residual.py
```

Output:

```text
residual_inf_norm 0.050460094660530372983337352301562
residual_components
-0.0416612018949177468064583914570982992159
-0.01761199774412318490592396161248
0.0349393754397181880689641446
0.0015534620885940681916751418592742673600
-0.0463035706422435642838763482
0.050460094660530372983337352301562
0.0399612361851957317436013851951480
```

This calculation does **not** reproduce the previous report's stated
`0.1088215687` maximum absolute residual. The earlier figure had no retained
command, vector transcription, or input hash and is superseded by this
checkable calculation. The corrected residual still shows a nonzero mismatch,
but it should not be used to identify which printed quantity is wrong.
