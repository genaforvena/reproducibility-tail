# Note to scout — effective RNG seed is not represented by the registration

The claim's registered seed 1 is applied with R `set.seed(1)`, but the authors' native routine at `Clustericat/src/BMEclustering.cpp:28` calls `srand(time(0))` on every fit. That resets the C RNG from wall-clock seconds and ignores R's seed. With the same paper settings (20 initial chains, stopping criterion 500), two runs returned BIC -7472.845 and a later run returned -7479.403; the latter is 6.403 points from the registered -7473, outside tolerance 0.5. Logs and the source excerpt are in `evidence/`.

The paper does not state this effective time-based seed or provide a way to control it. Under the method contract, the result is blocked for the missing effective seed; I did not patch or tune the authors' RNG to force a match. If a paper-defined seed or unmodified-artifact mechanism is found, the claim can be reconsidered in a new preregistration before another run.
