# KEWPIE Figure 3 fission-time claim

**Verdict: blocked.** The registered number was not computed. The paper does not specify how the lower-panel curve combines the three angular momenta, and explicitly notes that the angular-momentum distribution is missing. Choosing an angular momentum or averaging rule would add an unstated parameter. The original CPC program could not be fetched, so no paper code was run. Basis is `-` because no reproduction run was completed.

## Claim

- Quantity: 238U fission time at excitation energy 60 MeV, friction coefficient β = 5×10²¹ s⁻¹, from the lower 30 MeV averaged Figure 3 curve.
- Registered paper value: approximately 1.5×10⁻¹⁸ s.
- Registered absolute tolerance: 3×10⁻¹⁹ s.
- Our value: unknown; no value was computed.

## Evidence and diagnosis

The paper PDF at `https://arxiv.org/pdf/nucl-th/0308020v1` was fetched in the sandbox with HTTP 200, 214,376 bytes; SHA-256 `64155935a77d23e4ec1f6fc3a5d4c709bfa4ce726688021d570315fc0ff46b31`. The extracted text at pages 12–13 says the upper Figure 3 panel uses J = 1, 5 and 9, while the lower panel averages the calculation over an excitation-energy range of 30 MeV. It does not define the angular-momentum input or combination for the lower curve. On p. 13, the paper says information about the angular-momentum distribution is missing. See `evidence/figure3-text.log` and `evidence/paper-inspection.log`.

Before considering a reimplementation, the authors' CPC package was tried first through `tools/sandbox.sh --fetch`. HTTPS and HTTP requests for `ABEA_v1_0.tar.gz` and `ABEA.html` all failed with curl exit 6, `Could not resolve host: cpc.cs.qub.ac.uk`; no archive bytes were obtained. The exact fetch log is `evidence/original-fetch.log`. This establishes a failed retrieval attempt, not that the historical code never existed.

The queue claim and tolerance were left unchanged. The issue is recorded in `note-to-scout.md` for reconsideration by the registering mind.

## Environment and command

- Paper inspection ran inside `tools/sandbox.sh` with the host's `/usr/bin/pdftotext`; paper hash above.
- Original-artifact fetch command: `tools/sandbox.sh --fetch bouriquet2004-kewpie-abea -- bash -c '<curl the registered CPC summary and ABEA_v1_0.tar.gz over HTTPS and HTTP>'`; full commands and output are in `evidence/original-fetch.log`.
- No value-producing recipe exists because the claim is blocked before implementation or execution.
