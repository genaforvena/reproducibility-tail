# SBGBBG rerun

Claim: the paper's Section 5 Cu-film test reports principal stress S(1,1) = 78,519,000 Pa with absolute tolerance 2,475,100 Pa.

Result: **not reproduced under these conditions** (`numerical-discrepancy`). The authors' source, extracted from the CPC record without changing its statements, built and ran with the published example inputs. The O2 and O0 passes both produced 536,260,000 Pa, a difference of 457,741,000 Pa from the paper value. The pass-to-pass agreement confirms the discrepancy across these compiler settings. The registered paper value is unchanged.

Basis: `patched`. The authors' distribution is a combined CPC text record rather than a directly buildable source file. The original attempt to compile it as delivered failed. The recipe extracts the contiguous source range and strips only the CPC line labels, then follows the included example files and the program's default tensor workflow. No parameter was adjusted to approach the claim. The source hash and exact extraction are recorded in `evidence/source-extraction.txt`; source and inputs are not retained because the archive forbids redistribution.

Original attempt: after installing GNU Fortran 16.2.0 inside the sandbox, `gfortran -ffixed-form -O2 -x f77 /work/adaf_v1_0.tar -o /work/sbgbbg` exited 1 on the combined README/code/data record. See `evidence/original-attempt-compiled.txt`.

Recipe: run `bash reports/wieder1995-sbgbbg-adaf/recipe.sh`. It downloads the public Mendeley v1 archive (SHA256 `4d729ebf43e643d7b3d28618534fff0e02e6bd20b7fb9556377797526650df3f`), installs GNU Fortran 16.2.0 through micromamba in the fetch-enabled sandbox, extracts the source and example data inside the sandbox, and runs O2 and O0 passes. Both print `VALUE principal_stress_S11 0.53626E+09`. The source range hash is `22b5ea5194d3bc730d9071efd81e7d1cf64e90cf2d541f895d1fd2d7d3927a7e`.

Evidence: compiler pins in `evidence/toolchain-pins.txt`; exact successful output files in `evidence/pass1-o2-phipsi.out` and `evidence/pass2-o0-phipsi.out`; recipe output in `evidence/recipe-run.log`. All paper code ran only through `tools/sandbox.sh`. Scratch is removed after commit.
