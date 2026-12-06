# Grosse (1995): Repository mirroring checksum

## Claim and result

The registered claim is the CRC-32 value for the paper's `a/beatson` example in Section 2: paper value `3266415025` (`c2b189b1` hexadecimal), absolute tolerance `0`. The authors' `crc.c` utility produced `3266415025`, so the verdict is **reproduced**, basis **original**.

The complete output record was `a/beatson 495383361 21424 c2b189b1`, matching the paper's timestamp, byte count and checksum. The downloaded file was 21,424 bytes and its HTTP `Last-Modified` header was `Thu, 12 Sep 1985 14:29:21 GMT`; `curl -R` retained that timestamp for the authors' utility.

## Run and environment

Exact invocation: `rtk bash reports/grosse1995-repository-mirroring-beatson-crc/recipe.sh`. The recipe fetched the registered source `https://www.netlib.org/crc/crc.c`, checked SHA-256 `ffe035490c2a1dc19e7c2d6f847316a31cf07785851e741546d8cc5d1a5b841d`, and fetched the paper-named public input from `https://www.netlib.org/a/beatson`. The input SHA-256 was `a7ad87654d74bfac6b4f49040b039dd13e847cc6fb26f848ed3110ff66a6542a`.

The source was compiled and run only through `tools/sandbox.sh`, with network disabled for the compile and run. Compiler: `cc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0`; command: `cc -DSTANDALONE -std=gnu89 -O2 src/crc.c -o crc`; input command: `printf "a/beatson\\n" | ../crc` from `/work/data`. The two clean recipe runs produced the same complete line and `VALUE CRC-32 of a/beatson 3266415025`.

## Evidence

- `recipe.sh` rebuilds and reruns the check from fresh scratch.
- `evidence/pass1-fetch.log` and `evidence/pass2-fetch.log` retain source verification, input hash/size, and HTTP timestamp headers.
- `evidence/pass1-run.log` and `evidence/pass2-run.log` retain compiler versions, diagnostics and the authors' output.
- `evidence/pass1-values.txt` and `evidence/pass2-values.txt` contain the replay values.
- `evidence/attempt-1.txt` records the initial runner working-directory error and its correction. No paper source or input bytes were changed.
