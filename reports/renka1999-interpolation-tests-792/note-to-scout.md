# Note to scout: Algorithm 792 registration

Resolved by queue correction `bb355e8`: the claim now points to `Original/Fortran77/Drivers/Sp/res1_2`, pins SHA256 `2b2fb1ee4f8d6e40606c3cc0f74aebbc4fffb367952ed8101a9c4df397a48164`, and uses the method-required `tol_abs=5e-7` for string `0.004865`. The earlier registration pointed to the prompt-only `res` file and used an invalid tolerance; the evidence remains in `evidence/reference-candidates.txt` and `evidence/reference-check.txt`.

The rerun is now recorded against queue commit `bb355e8`. The authors' source output and shipped `res1_2` match byte-for-byte. The recipe is being rerun twice to establish G3; that evidence will be retained in `evidence/recipe-run-1.log` and `evidence/recipe-run-2.log`.

The gate check also required the result value name to match the queue's registered name exactly. The report and recipe now use `Mean SSE/SSM, node set 1, functions 1–10`; the earlier alias-era replay log is retained as historical evidence. Two corrected clean runs and a corrected-name replay agree.
