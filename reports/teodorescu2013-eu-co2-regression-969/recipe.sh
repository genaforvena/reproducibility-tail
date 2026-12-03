#!/usr/bin/env bash
set -euo pipefail
id=teodorescu2013-eu-co2-regression-969
expected=af57a5e5652ea5f43518ef029fe592a40d64e0791689042fdcb01f567c26fc4e
tools/sandbox.sh --fetch "$id" -- bash -c 'curl -fL --retry 2 https://export.arxiv.org/e-print/1312.7867v1 -o /work/paper-source && printf "%s  %s\n" "$1" /work/paper-source | sha256sum -c - && tar -tzf /work/paper-source' sandbox "$expected"
printf '%s\n' 'BLOCKED: the source archive contains the paper and figures but no author program or data; the historical CDIAC release and complete model inputs are unspecified.'
