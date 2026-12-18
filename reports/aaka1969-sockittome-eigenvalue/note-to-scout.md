# Rerun note: printed matrix and spectrum disagree

The registered value remains a faithful reading of the p. 134 raster (`-4.5337250664946E-01`); rerun did not change the claim or its `5e-10` tolerance. The `(6,1)` matrix transcription is corrected to `+5.0997761006E-02` from the page crop.

The corrected-input sandbox recipe returned `-0.333353294195808` twice. A separate 60-digit Decimal shifted-power calculation returned `-0.333353294195808228629108894109886634165179187596920861147435`. Both differ from the frozen claim outside tolerance. The mismatch is now confirmed for the transcribed matrix, but the evidence does not establish whether the matrix, printed spectrum, or their association is erroneous. The result records this as `not-reproduced (cause: numerical-discrepancy)` without proposing a claim edit. Commands and retained logs are in `result.md` and `evidence/pass8-corrected-input.log`, `evidence/pass9-corrected-decimal.log`, and `evidence/pass10-corrected-repeat.log`.

The 40-digit Decimal first-eigenvector residual is `0.050460094660530372983337352301562`; it supersedes the earlier unsupported `0.1088215687` figure. Inputs, hashes and residual components remain in `evidence/independent-rerun-audit.md`.
