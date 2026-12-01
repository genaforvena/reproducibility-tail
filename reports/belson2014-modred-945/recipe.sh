#!/usr/bin/env bash
# Rebuild and run the registered SISO OKID claim from the authors' TOMS 945 archive.
set -euo pipefail
ID=belson2014-modred-945
URL=https://netlib.org/toms/945.zip
SHA=185c04612a422935cce71c17d4ca063ab3f1a1401f02f80eec8c511069027e88
MAMBA_SHA=9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
cd "$root"
mkdir -p "$E" "$SCR"
cp "$E/environment-explicit.txt" "$SCR/environment-explicit.txt"

# Fetch and verify the registered archive, then install the exact Python 2.7/NumPy environment.
tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail; cd /work; curl -fL --retry 2 -o 945.zip '$URL'; echo '$SHA  945.zip' | sha256sum -c - > archive-check.txt 2>&1; python3 -c 'import zipfile; zipfile.ZipFile(\"945.zip\").extractall(\"source\")'; curl -fLs --retry 2 https://micro.mamba.pm/api/micromamba/linux-64/latest -o micromamba.tar.bz2; echo '$MAMBA_SHA  micromamba.tar.bz2' | sha256sum -c - > micromamba-check.txt 2>&1; tar -xjf micromamba.tar.bz2 -C /work bin/micromamba; /work/bin/micromamba --version > micromamba-version.txt; /work/bin/micromamba create -y -p /work/env --file /work/environment-explicit.txt > environment-install.txt 2>&1; /work/bin/micromamba run -p /work/env python -V > toolchain-version.txt; /work/bin/micromamba run -p /work/env python -c 'import numpy; print(numpy.__version__)' >> toolchain-version.txt"
cp "$SCR/archive-check.txt" "$E/archive-check.txt"
cp "$SCR/micromamba-check.txt" "$E/micromamba-check.txt"
cp "$SCR/micromamba-version.txt" "$E/micromamba-version.txt"
cp "$SCR/environment-install.txt" "$E/environment-install.txt"
cp "$SCR/toolchain-version.txt" "$E/toolchain-version.txt"
cp "$SCR/source/945/tests/files_okid/SISO/Markovs_Matlab_output1.txt" "$E/shipped-reference.txt"
echo "e9071103b9ccdb60b2799d5dc61b42e7ce45c319c6bcb74789445052e3bbfe2a  $E/shipped-reference.txt" | sha256sum -c -

# The authors' README command is tried first and kept intact. Its unittest runner returns zero
# even when unrelated cases fail, so record the actual summary and exit status in the log.
set +e
tools/sandbox.sh "$ID" -- bash -lc 'set -uo pipefail; cd /work/source/945; /work/bin/micromamba run -p /work/env python setup.py install > /work/original-attempt.txt 2>&1; INSTALL_STATUS=$?; if [ "$INSTALL_STATUS" -eq 0 ]; then /work/bin/micromamba run -p /work/env python -c "import modred.tests; modred.tests.run()" >> /work/original-attempt.txt 2>&1; TEST_STATUS=$?; else TEST_STATUS=99; fi; echo install_exit=$INSTALL_STATUS test_exit=$TEST_STATUS >> /work/original-attempt.txt; test "$INSTALL_STATUS" -eq 0 && grep -q "FAILED (errors=4, skipped=2)" /work/original-attempt.txt'
ORIGINAL_STATUS=$?
set -e
cp "$SCR/original-attempt.txt" "$E/original-attempt.txt"
test "$ORIGINAL_STATUS" -eq 0

# Isolate the registered OKID test after the full suite's unrelated POD/DMD errors.
tools/sandbox.sh "$ID" -- bash -lc 'cd /work/source/945; /work/bin/micromamba run -p /work/env python -c "import unittest, modred.tests.testokid as t; s=unittest.TestSuite([t.TestOKID(\"test_OKID\")]); r=unittest.TextTestRunner(verbosity=2).run(s); raise SystemExit(not r.wasSuccessful())" > /work/okid-only.log 2>&1'
cat > "$SCR/measure.py" <<'PY'
import os
import util
from okid import OKID
base = "/work/source/945/tests/files_okid/SISO"
inputs = util.load_array_text(os.path.join(base, "inputs.txt"))
outputs = util.load_array_text(os.path.join(base, "outputs.txt"))
reference = util.load_array_text(os.path.join(base, "Markovs_Matlab_output1.txt"))
reference = reference.reshape((inputs.shape[0], -1))
markovs = OKID(inputs, outputs, reference.shape[1])
print("VALUE SISO second OKID Markov parameter %.16g" % markovs[1, 0, 0])
PY
for pass in 1 2; do
  tools/sandbox.sh "$ID" -- bash -lc "cd /work/source/945; PYTHONPATH=/work/source/945/src:/work/source/945/tests /work/bin/micromamba run -p /work/env python /work/measure.py > /work/value.$pass.log 2>&1"
done
cp "$SCR/okid-only.log" "$E/okid-only.log"
cp "$SCR/value.1.log" "$E/value-pass-1.log"
cp "$SCR/value.2.log" "$E/value-pass-2.log"
V1="$(awk '/^VALUE / {print $NF}' "$E/value-pass-1.log")"
V2="$(awk '/^VALUE / {print $NF}' "$E/value-pass-2.log")"
test -n "$V1" && test "$V1" = "$V2"
echo "VALUE SISO second OKID Markov parameter $V1"
