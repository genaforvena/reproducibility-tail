#!/usr/bin/env python3
"""Validate the paper's 210-sample expression/genotype join.

Frommlet et al. (2010), Section 4 (paper pp. 16-17), pool 210 unrelated
CEU/YRI/CHB/JPT samples. GSE6536 publishes both per-sample and
across-population-normalised values; this check selects the latter, as the
paper describes median normalisation across individuals within populations.
Run only in the paper sandbox against the fetched public files.
"""
import gzip
import math
from pathlib import Path

DATA = Path("/work/data")
SUFFIX = "_across_population_normalised"
EXPECTED = {"CEU": 60, "YRI": 60, "CHB": 45, "JPT": 45}


def rows(path):
    with gzip.open(path, "rt", encoding="utf-8", errors="replace") as stream:
        for line in stream:
            yield line.rstrip("\r\n").split("\t")


titles = None
characteristics = None
target = None
for row in rows(DATA / "GSE6536_series_matrix.txt.gz"):
    if row[0] == "!Sample_title":
        titles = [cell.strip('"') for cell in row[1:]]
    elif row[0] == "!Sample_characteristics_ch1":
        characteristics = [cell.strip('"') for cell in row[1:]]
    elif row[0] == '"hmm32074-S"':
        target = row[1:]
        break

if titles is None or characteristics is None or target is None:
    raise SystemExit("missing sample metadata or hmm32074-S in GSE6536 matrix")
if len({len(titles), len(characteristics), len(target)}) != 1:
    raise SystemExit("sample metadata and expression value columns differ in length")

selected = [(title[:-len(SUFFIX)], i) for i, (title, group) in enumerate(zip(titles, characteristics))
            if title.endswith(SUFFIX) and group.startswith((
                "HapMap CEU_parent", "HapMap YRI_parent", "HapMap CHB", "HapMap JPT"))]
ids = [sample for sample, _ in selected]
if len(ids) != 210 or len(set(ids)) != 210:
    raise SystemExit(f"expected 210 unique normalised samples, got {len(ids)}")

observed = {}
for population, count in EXPECTED.items():
    panel = None
    for chromosome in range(1, 23):
        path = DATA / f"genotypes_chr{chromosome}_{population}_r24_nr.b36_fwd.txt.gz"
        with gzip.open(path, "rt", encoding="utf-8", errors="replace") as stream:
            header = stream.readline().split()
        current = set(header[11:])  # columns 1-11 are marker metadata/QC_code
        if panel is None:
            panel = current
        elif current != panel:
            raise SystemExit(f"{population}: sample header differs on chromosome {chromosome}")
    found = sorted(set(ids) & panel)
    observed[population] = found
    if len(found) != count:
        raise SystemExit(f"{population}: expected {count} matched IDs, got {len(found)}; "
                         f"selected IDs={ids[:4]!r}; panel IDs={sorted(panel)[:4]!r}")

all_found = [sample for found in observed.values() for sample in found]
if len(set(all_found)) != 210 or set(all_found) != set(ids):
    raise SystemExit("normalised GEO sample IDs do not partition across the four genotype panels")

values = [float(target[i]) for _, i in selected]
if not all(math.isfinite(value) for value in values):
    raise SystemExit("non-finite hmm32074-S value in selected expression columns")

print("GSE6536 total sample columns:", len(titles))
print("across-population-normalised unique individuals:", len(ids))
for population in EXPECTED:
    print(f"{population} genotype overlap: {len(observed[population])}")
print("hmm32074-S finite values:", len(values))
print("hmm32074-S range:", min(values), max(values))
