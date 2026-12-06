# Setup attempt notes

The first combined fetch and inspection shell had a path typo (`tools.sandbox.sh` instead of `tools/sandbox.sh`) for the second sandbox call and stopped before running R. The first package invocation then selected `/bin/sh` while requesting `pipefail`; dash rejected the shell option before package code ran. The corrected original attempt used `tools/sandbox.sh ... -- bash -lc ...`, installed the unchanged archive, and ran the authors' shipped vignette successfully. These were launcher/setup errors, not failures of the artifact.
