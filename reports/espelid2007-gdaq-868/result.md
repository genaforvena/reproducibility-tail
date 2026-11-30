# TOMS 868 — Espelid (2007), Globally Doubly Adaptive Quadrature

**Verdict: reproduced** (basis `patched`). The claimed value was computed by
the authors' own `da3glob.m`; one line was added back to a copy of that file
because the archived copy is truncated at EOF.

## Claim

`queue/espelid2007-gdaq-868.json` registers one `artifact-reference` value:
the third entry of the printed `q` vector in the shipped
`Matlab/Drivers/simple_test.m`:

```
%q =
%   0.01349248564949   0.01349248564947   0.01349248564949   0.01349248564947
```

That entry is `da3glob(@simple_example,[0,1],1e-12,0,1)`. The shipped trace
also reports `nfun = 337` for this call. Tolerance 1e-12 absolute was fixed
by the scout at 2026-11-27T19:04:40Z before any run.

- Paper/shipped: **0.01349248564949**
- Ours: **0.013492485649489407** (difference **5.9e-16**); `nfun = 337`
- Basis: `patched`; verdict from the registered tolerance.

## What ran, and where the evidence is

Fetched `https://netlib.org/toms/868.zip` inside `tools/sandbox.sh --fetch`:
35734 bytes, sha256 `4517c58ebf74b3ac0721daed96d9744fcec6b55d508c9aff30c46de342fbb5b3`.
The zip was unpacked with `unzip`, never executed as a script. The shipped
driver (`eafe8e6b…00f6`), integrand, `da3glob.m` (`8ece7c94…0fe9`) and
sibling `da2glob.m` (`7130aa24…4f74`) all hash-match the recorded values in
`evidence/member-hashes.txt`. GNU Octave 10.3.0 was installed from
conda-forge through micromamba inside the sandbox fetch step
(`evidence/octave-version.txt`).

G1 original attempt (`evidence/original-attempt.log`,
`evidence/original-stderr.txt`): the authors' `simple_test.m` was run
unchanged. It exits 1. The shipped `Matlab/Src/da3glob.m` has 487 lines and
ends inside the final `if`, with no closing `end`, so Octave reports
`syntax error near line 488, column 0`. The driver's later `quadl` call also
refers to a function absent from Octave 10.3.0; the run never reached it, and
that call computes the fourth (unclaimed) value.

Patch fidelity (G2): `evidence/diff-shipped-vs-patched.txt` shows exactly one
added line at EOF (`487a488`, `   end`). It closes the last local function's
final `if`; the authors' own sibling `da2glob.m` ends the identical `rule33`
tail with the same line (`evidence/reference/da2glob.m`, last line). No
weight, tolerance, integrand, call argument or other statement was edited.
With this closure, our caller `evidence/ours-run.m` invokes the authors'
`da3glob` with the arguments documented in `simple_test.m`; both passes
print `VALUE da3glob_q 0.013492485649489407` and `nfun=337`
(`evidence/pass1-stdout.txt`, `evidence/pass2-stdout.txt`). Pass 2 repeats
from a fresh unpack of the same archive bytes.

`bash reports/espelid2007-gdaq-868/recipe.sh` prints:

```
VALUE da3glob q_estimate(3) (shipped Matlab/Drivers/simple_test.m) 0.0134924856494894
```

## Negative results kept

The two-`end` patch was tried first and Octave rejected it with
`inconsistent function endings`; the local functions in these files end
implicitly at the next `function`, so only the trailing `if` needs closing.
The first version of the recipe had an argv offset error in the value parser
and exited before printing `VALUE`; its log is
`evidence/first-recipe-attempt.log`. The parser was corrected, not the
claim or the tolerance. Octave prints two `error: ignoring const
execution_exception& while preparing to exit` lines at interpreter shutdown
on stderr; both patched passes still exit 0 and print the value.

The archive's `Doc/READ.ME` permits use, copying and distribution without
fee provided its notice is included; redistribution follows the Netlib/ACM
terms under which the archive was fetched.

## Rebuilding

`bash reports/espelid2007-gdaq-868/recipe.sh` fetches and hash-checks the
archive, installs Octave if absent, records the failed original attempt,
applies the one-line closure to copies in two passes, and prints one
`VALUE` line. `tools/replay.py --repo . --id espelid2007-gdaq-868` wipes the
scratch directory and reruns the same recipe for G5.

A clean replay at 2026-11-30T15:35:29Z (118 s, scratch wiped first and
Octave reinstalled in the sandbox) reported `AGREES`; its log is
`evidence/replay-2026-11-30T153529Z.log`.
