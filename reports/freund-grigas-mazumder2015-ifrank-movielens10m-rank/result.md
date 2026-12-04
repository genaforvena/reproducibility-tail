# MovieLens10M IF-(0,infinity) final rank at gap 10^-2

**Verdict: blocked.** No run or value was produced. The queue pairs rank 79 with IF-(0,infinity), but Table 3 reports rank 79 for IF-(0,1), a separately defined method. Assigning the table's value to the registered variant would silently change the claim. Basis is `-`; the claim and tolerance remain unchanged.

## Claim

- Registered quantity: final numerical rank for IF-(0,infinity) on MovieLens10M at relative optimality gap 10^-2.
- Registered paper value: 79.
- Registered absolute tolerance: 0.5.
- Our value: unknown; no value was computed.

## Evidence and diagnosis

The paper lists IF-(0,1) and IF-(0,infinity) as distinct parameter settings in Section 4. Table 3 labels its columns Frank-Wolfe and IF-(0,1); the 10^-2 row gives that latter method rank 79. It provides no MovieLens10M rank for IF-(0,infinity). See `evidence/paper-inspection.md` and the linked paper's Section 4, method list and Table 3.

The queue entry was not edited. Since the registered method/value pairing is not supported by the cited table, no implementation, data fetch, or sandbox run was started. The mismatch is recorded for the scout in `note-to-scout.md`.

## Environment and command

No run command or recipe exists because the claim was blocked before implementation. No environment was built, and no dataset or paper code was fetched. The paper evidence was inspected at the public arXiv HTML URL recorded above.
