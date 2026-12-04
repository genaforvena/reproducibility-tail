# Rerun result: Hämäläinen Fisher ub1

## Verdict

**Reproduced**, basis **reimplemented**.

The registered value is `ub1=0.0107` with absolute tolerance `0.00005`. The paper-based implementation returned `0.0107264252242418`, a difference of `0.0000264252242418`, within the registered tolerance. Two sandbox passes agreed exactly at the recorded precision.

## Claim and registration

- Source: Hämäläinen (2014), Section 8, Table 2, setting 1, row `m(XA)=269`.
- Registered inputs: `n=1000`, `m(X)=500`, `m(A)=500`; registered ub1 value `0.0107`, tolerance `0.00005`.
- Queue commit: `27e61b3071454a813a572514d27223fd6b9e15e7`. The claim and tolerance were not edited.
- The source table also prints the one-sided Fisher value `0.0096`; the computed tail is `0.00961714689192479`.

## Original artifact and implementation

The registered arXiv source archive was fetched through `tools/sandbox.sh --fetch` and has SHA-256 `1220e1a2e620adca8260f3347334e51fe929ba174abb6ae492e6af9eca09996a`. It contains a TeX manuscript and two EPS figures, with no executable author code or driver; see `evidence/original-attempt.log` and `evidence/source-inspection.txt`. The original attempt is therefore `not-possible`, and the result is labelled `reimplemented`.

`impl/ub1.py` follows the Section 2 probability expression `ub1 = p0 * P(XA)P(not-X not-A)/delta(X,A)`. It computes `p0` from the hypergeometric probability in Section 1 and uses the table counts directly. The formula parameters were checked against Section 8, Table 2. The paper's equivalent form `p0 * (1 + P(X not-A)P(not-X A)/delta(X,A))` is computed as an arithmetic cross-check. A second independent check sums the exact one-sided Fisher tail using Section 1 and the adjacent-term ratio from Section 2; it obtains `0.00961714689192479`, which rounds to the printed `0.0096` and is below the ub1 bound.

## Command and environment

- Exact recipe: `bash reports/hamalainen2014-fisher-ub1-n1000/recipe.sh`.
- Each run uses `tools/sandbox.sh hamalainen2014-fisher-ub1-n1000 -- python3 /work/impl/ub1.py`.
- Environment: Python 3.12.3 standard library only; CPU quota 200%, memory cap 3 GiB, wall cap 3600 seconds, no network during calculation. The archive was fetched only in the earlier `--fetch` step.
- Evidence: `evidence/pass1.log`, `evidence/pass2.log`, and the source inspection files listed above.

`G1` passes because the source archive was checked and no author implementation exists. `G2` passes because the equations and inputs were checked against the paper. `G3` passes because two recipe runs agree. `G5` remains `na` until a scheduled clean replay; `G6` is `na` for this reproduced result.
