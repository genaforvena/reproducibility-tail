# RAPGAP archived reference run

Status: blocked. The registered value is the authors' archived cross-section 12.20982 nb for seed 213123 and 5,000 events (absolute tolerance 5e-6). No value was produced in this rerun.

The original sandbox compile failed because no compiler was initially installed. After installing GNU Fortran 16.2.0 in the sandbox, the untouched combined listing still failed as one source file. A bounded extraction of lines 5–21912 also failed: the listing defines `DVNOPT`, `RANUMS`, `ARINIT`, and `AREXEC` more than once. Selecting or altering those definitions would be a source patch outside the documented single-range extraction exception and requires a paper-based fidelity check. That check was not done, so no patched run or verdict is claimed.

Evidence: `evidence/original-attempt.log` and `evidence/extraction-attempt.log`; archive and embedded reference are preserved with hashes in the queue registration. The exact attempted recipe is `recipe.sh`. Basis is `patched` because the original artifact failed and a source extraction was attempted. G1 passed; G2 is not met; G3 and G5 are not applicable to this blocked result.
