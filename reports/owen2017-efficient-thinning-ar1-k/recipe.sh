#!/usr/bin/env bash
# Fetches the authors' arXiv v7 Appendix R code, creates a pinned R environment,
# and runs the registered Table 1 case. All paper code runs via tools/sandbox.sh.
set -euo pipefail
ID=owen2017-efficient-thinning-ar1-k
PAPER=https://arxiv.org/html/1510.07727v7
PAPER_SHA=553807f88c20c233e1769eb4a2ced0c702f9e569925aeb0014338ee9d0fedb26
MM=https://micro.mamba.pm/api/micromamba/linux-64/2.10.0
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
E="$here/evidence"
SCR=/mnt/mishe-scratch/reproducibility-tail/$ID
mkdir -p "$E"
cd "$root"

echo "== fetch paper and pinned runtime installer; install R 4.4.3 (sandbox, network enabled)"
SANDBOX_FILE_KB=409600 tools/sandbox.sh --fetch "$ID" -- bash -lc "set -euo pipefail
  rm -f /work/paper.html /work/conda-explicit.txt
  rm -rf /work/bin /work/r-env
  curl -fLsS --retry 2 '$PAPER' -o /work/paper.html
  echo '$PAPER_SHA  /work/paper.html' | sha256sum -c -
  mkdir -p /work/bin
  curl -fLsS '$MM' | tar -xj -C /work/bin --strip-components=1 bin/micromamba
  test \"\$(/work/bin/micromamba --version)\" = 2.10.0
  /work/bin/micromamba create -y -q -p /work/r-env -c conda-forge 'r-base=4.4.3'
  /work/bin/micromamba list --explicit -p /work/r-env > /work/conda-explicit.txt
  /work/bin/micromamba run -p /work/r-env R --version | head -n 2
" > "$E/fetch-and-env.log" 2>&1 || { cat "$E/fetch-and-env.log"; exit 1; }
tail -5 "$E/fetch-and-env.log"

echo "== extract the authors' Appendix R code from the version-pinned HTML"
python3 - "$SCR/paper.html" "$SCR/appendix.R" <<'PY'
from html.parser import HTMLParser
from html import unescape
from pathlib import Path
import sys

class Appendix(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.active = False
        self.parts = []
    def handle_starttag(self, tag, attrs):
        if tag == "pre" and dict(attrs).get("id") == "Sx2.p1.1":
            self.active = True
    def handle_endtag(self, tag):
        if tag == "pre" and self.active:
            self.active = False
    def handle_data(self, data):
        if self.active:
            self.parts.append(data)

parser = Appendix()
parser.feed(Path(sys.argv[1]).read_text(encoding="utf-8"))
code = unescape("".join(parser.parts))
if not code or "kopt = function" not in code or "getkmax = function" not in code:
    raise SystemExit("authors' Appendix R code block not found")
Path(sys.argv[2]).write_text(code, encoding="utf-8")
print(f"extracted {len(code.splitlines())} lines; sha256 follows")
PY
sha256sum "$SCR/appendix.R" | tee "$E/appendix.sha256"
cp "$SCR/appendix.R" "$E/appendix.R"
cp "$SCR/conda-explicit.txt" "$E/conda-explicit.txt"

echo "== G1 original attempt: run the authors' kopt for the registered inputs"
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail
  /work/bin/micromamba run -p /work/r-env Rscript -e '\''source("/work/appendix.R"); cat("R_VERSION", as.character(getRversion()), "\\n"); cat("AUTHOR_KOPT", kopt(theta=1, rho=0.99), "\\n")'\''
' > "$E/original-attempt.log" 2>&1
cat "$E/original-attempt.log"

echo "== registered value"
tools/sandbox.sh "$ID" -- bash -lc 'set -euo pipefail
  /work/bin/micromamba run -p /work/r-env Rscript -e '\''source("/work/appendix.R"); cat("VALUE optimal thinning factor at theta 1 rho 0.99", kopt(theta=1, rho=0.99), "\\n")'\''
'
