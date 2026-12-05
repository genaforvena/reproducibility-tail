# Netlib MaGIC source recovery

The preregistered source is the public Netlib directory `https://netlib.org/magic/`, fetched inside `tools/sandbox.sh --fetch`. The documented mixed-case names in the 1990 guide do not match several lowercase paths in the Netlib index on this case-sensitive host. The unmodified documented first build therefore failed looking for `MaGIC.m4` and `MaGIC.U`; its log is `original-attempt.log`.

The sequential driver `magic1.c` is published at `https://netlib.org/magic/magic1.c` but omitted from the directory index. The uppercase URL `https://netlib.org/magic/MaGIC1.c` returned HTTP 404. The clean recipe fetches the lowercase published file, records checksums before build, then creates case-preserving aliases in scratch for `MaGIC1.c`, `MaGIC.h`, `MaGIC.U`, `MaGIC.m4`, `TR.c`, and `Makefile` to the corresponding published lowercase files. It runs the documented `make depend` and `make sequential` commands with `LOCLIB=` (the Sequent-only `-lseq` library is not present) and `MAGLIB=/work/magic/mstuff` (to use the fetched help/data files without installation).

The sequential path avoids the parallel implementation's Sequent-only `<parallel/parallel.h>`. No algorithm source was edited. The full fidelity evidence still treats the case aliases and host build settings as a portability patch; it does not label the result build-only.
