# Thomas & Sunny 1978: IMUG inner multiplicity

**Verdict: blocked.** No value is recorded because the authors' program could not be executed in the available sandbox. The registered value is 5 with absolute tolerance 0.5; the claim and tolerance are unchanged. Basis: not established.

## Claim

The CPC Program Summary for catalogue AAAJ states that gamma(1,0,0,0,0,-1) in D(2,0,0,0,0,-2) is 5.

## Original artifact attempt

The registered Mendeley archive was fetched using `tools/sandbox.sh --fetch`. Its SHA-256 is `5c5a7b2e5ffb468bc82df18522a72bec1fa06798ece21f30cae622644a303c5b`, matching the queue record. The fetched file is gzip-compressed source, not a tar archive; after decompression it is ASCII DEC BASIC-PLUS line-image text. The archive identifies the DEC BASIC-PLUS language manual and the program as an inner multiplicity calculation.

No BASIC-PLUS interpreter or PDP-11 emulator is available in the sandbox PATH. Therefore the original program was not executed, and no output can be compared with the claim. The first inspection command incorrectly piped the gzip payload to tar; this failed attempt and the correcting inspection are preserved in `evidence/original-attempt.log`.

The queue records an academic/non-profit CPC licence that prohibits source redistribution. The archive source is not included in this report.

## Command and evidence

`recipe.sh` fetches the published archive inside the sandbox, checks its registered SHA-256, decompresses it, and records the unavailable runtime. The exact commands and observations are in `evidence/original-attempt.log`. No environment pin beyond the sandbox host is relevant because the program did not run.

## What would unblock this

A BASIC-PLUS runtime or compatible PDP-11 environment made available within the permitted sandbox and cost limits would allow the original artifact to be tried. Until then, the result stays blocked and `ours` remains null.
