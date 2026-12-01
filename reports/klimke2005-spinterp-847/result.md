# Algorithm 847: spinterp

Claim: the authors' shipped `Doc/spexamples_v2.1.pdf` transcript reports
`estRelError: 0.0090` for `spdemo.m`; registered absolute tolerance is 0.00005.
The recipe produced 0.00898587131271844, a difference of 0.00001412868728156,
so the claim is reproduced under these conditions. Basis: `patched`: the original
MATLAB driver ran after installing Octave 10.3.0 in the sandbox, and the recipe
uses a small extraction wrapper for the value that `spdemo` computes in a local
function variable. The wrapper repeats the literal function, dimension, options,
and `spvals` call in the shipped `spdemo.m` lines 16–26; no source was changed.

Original attempt: the sandbox initially had no Octave (`octave: command not
found`). Octave 10.3.0 was installed with micromamba from conda-forge and the
unchanged `spdemo.m` ran to completion; it displayed `estRelError = 8.9859e-03`.
The shipped driver plots results and does not return its local `z`, so the recipe
reads the same field from the same package call without the display-only plots.
The archive hash matched the scout's registered SHA256.

Environment: x86_64 Linux sandbox, Octave 10.3.0 (conda-forge), micromamba;
source archive SHA256 `406d855e…3ace3ea`. The archive includes `Doc/LICENSE.txt`;
the package is distributed as ACM TOMS Algorithm 847 software (no separate
licence terms were stated in the inspected text).

Exact command: `bash reports/klimke2005-spinterp-847/recipe.sh`. Logs, the
authors' reference PDF, archive hash check, toolchain version, and replay evidence
are under `reports/klimke2005-spinterp-847/evidence/`.
