# Scope reconciliation

Scout corrected the queue in commit `f10c9dd` to register the paper example's 1988–2008 files. The paper PDF, Section 2, printed page 5, lines around 405–414 in `pdftotext -layout`, sets `data_files = paste0(1988:2008, ".csv")`; the queue now names the same year range and retains value 0.9329374752 and tolerance 5e-11.

The earlier original-artifact attempt remains in `original-attempt.log` and `evidence/attempts.md`: the registered iotools source archive was installed and loaded under sandboxed R 4.4.3, but the archive has no benchmark driver. That attempt produced no coefficient. The 1987–2008 scope mismatch is resolved; the coefficient is still UNKNOWN until the full 1988–2008 calculation runs. The scout's estimated cost is 45 CPU minutes.
