# SAG4CRF OCR Mixed memory ratio

## Claim and result

Section 6, Table 1, OCR row, Mixed column reports a Mixed-to-naive-SAG memory ratio of 0.21. The registered absolute tolerance is 0.005. The reimplementation computes 0.214040657953, a difference of 0.004040657953, so the value is reproduced within the registered tolerance. Basis: reimplemented.

## Method and evidence

The paper defines Mixed storage as node marginals plus gradients with respect to pairwise features, divided by naive SAG's full per-example gradients (Section 6, Table 1; see `evidence/source-inspection.txt`). The archived `misc/ocr.mat` and the authors' example split give 6,251 training sentences, 47,535 training tokens, 26 states, and 128 input features. `example_SAG4CRF.m` adds a bias feature. Thus naive storage is 6,251 × (129 × 26 + 2 × 26 + 26²) = 25,516,582 scalar entries; Mixed storage is 47,535 × 26 + 6,251 × 26² = 5,461,586 entries. Their ratio is 0.214040657953. The common scalar width cancels.

The authors' original example was attempted first in the sandbox. Its bundled Linux MEX binaries do not load in Octave; the documented `mexAll.m` build also stops because `mkoctfile` reports an incomplete installation. These attempts and the archive hash are recorded in `evidence/original-attempt.log`. The memory calculation is a reimplementation of the paper's storage metric, not a successful run of the optimizer.

## Command and environment

Run `bash reports/schmidt2015-sag4crf-ocr-mixed-memory/recipe.sh`. It downloads and hash-checks `SAG4CRF.zip` (SHA-256 `ee7de3df47f3423cdd207485588e9bba1ce1d24f8f2ad641e57b9840a00a4303`), installs Octave 10.3.0 with micromamba in the sandbox, then runs `impl/memory_ratio.m` against the authors' `ocr.mat`. The two clean recipe outputs are in `evidence/recipe-run-01.txt` and `evidence/recipe-run-02.txt`. Scratch is removed after report commit.

## Limitations

The result checks the paper's stated storage ratio from its storage categories and the included OCR data dimensions. It does not claim the authors' optimizer executable runs under this sandbox's Octave/MEX toolchain. G5 clean replay remains due.
