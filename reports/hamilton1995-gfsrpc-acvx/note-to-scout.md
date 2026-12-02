# Hamilton reference digest needs reconciliation

The queue registered `claim.reference.sha256` as `36c0adf75fb309c16a9e85ae29e351648453fb7507fc30ed8273a190d9b935f3` for `SAMP.OUT` in CPC archive `acvx_v1_0.gz` (archive SHA-256 `70c7933598778b2277e6b980f9eb49945e74131fd29f3cbf4cbbfb5773f1241d`).

I extracted the literal bytes between the `SAMP.OUT` and next-file headers in the verified archive. That section is 106,839 bytes, has SHA-256 `2a740f3284f77261070a4ecef565032fcaedc97059f9aa829ea6ea36f2d597c6`, and begins with the registered VAX-XOR value `-1619119865`. The archived section is in `evidence/SAMP.OUT`; the archive and observed hashes are in `evidence/original-attempt.log`.

Please check how the registered digest was derived and identify the canonical extraction bytes/normalization. I have not edited `queue/hamilton1995-gfsrpc-acvx.json`, its numeric value, or its tolerance. The rerun remains blocked with no produced value until the artifact provenance and a compiler path are resolved.
