#!/usr/bin/env python3
"""Recreate the paper's MAF and identical-marker counts from HapMap Phase II.

Frommlet et al. (2010), Section 4, pp. 16-17: pool the four HapMap
populations, retain MAF > 0.05, then count identical genotype vectors once.
The vector uses the 210 expression samples established by validate_sources.py.
"""
import gzip
import sys
from pathlib import Path

DATA = Path("/work/data")
POPS = ("CEU", "YRI", "CHB", "JPT")
EXPECTED_SAMPLES = {"CEU": 60, "YRI": 60, "CHB": 45, "JPT": 45}
ALL_PANEL_SAMPLES = {"CEU": 90, "YRI": 90, "CHB": 45, "JPT": 45}
SUFFIX = "_across_population_normalised"
MISSING = 3


def sample_ids(include_trios=False):
    with gzip.open(DATA / "GSE6536_series_matrix.txt.gz", "rt", encoding="utf-8", errors="replace") as f:
        for line in f:
            row = line.rstrip("\r\n").split("\t")
            if row[0] == "!Sample_title":
                titles = [x.strip('"') for x in row[1:]]
            elif row[0] == "!Sample_characteristics_ch1":
                groups = [x.strip('"') for x in row[1:]]
            elif row[0] == '"hmm32074-S"':
                break
    prefixes = ("HapMap CEU", "HapMap YRI", "HapMap CHB", "HapMap JPT") if include_trios else (
        "HapMap CEU_parent", "HapMap YRI_parent", "HapMap CHB", "HapMap JPT")
    result = {title[:-len(SUFFIX)] for title, group in zip(titles, groups)
              if title.endswith(SUFFIX) and group.startswith(prefixes)}
    expected = 270 if include_trios else 210
    if len(result) != expected:
        raise ValueError(f"expected {expected} selected expression IDs, got {len(result)}")
    return result


def read_population(path, selected, expected):
    """Return rsID -> (sorted allele pair, selected-sample dosages)."""
    result = {}
    with gzip.open(path, "rt", encoding="ascii") as f:
        header = f.readline().split()
        columns = [i for i, sample in enumerate(header[11:], 11) if sample in selected]
        samples = [header[i] for i in columns]
        if len(samples) != expected or len(set(samples)) != expected:
            raise ValueError(f"{path.name}: selected {len(samples)} IDs, expected {expected}")
        for line in f:
            row = line.split()
            if len(row) <= max(columns):
                raise ValueError(f"short genotype row in {path.name}")
            pair = row[1].split("/")
            if len(pair) != 2 or any(len(a) != 1 for a in pair):
                raise ValueError(f"unsupported allele encoding {row[1]!r} at {row[0]}")
            a0, a1 = sorted(pair)
            if row[0] in result:
                raise ValueError(f"duplicate marker ID {row[0]} in {path.name}")
            vector = bytearray()
            for col in columns:
                call = row[col]
                if call in ("NN", "--", "00"):
                    vector.append(MISSING)
                elif len(call) == 2 and all(base in (a0, a1) for base in call):
                    vector.append(call.count(a1))
                else:
                    raise ValueError(f"unsupported genotype {call!r} at {row[0]}")
            result[row[0]] = ((a0, a1), bytes(vector))
    return result


def main():
    include_trios = sys.argv[1:] == ["--all-panel"]
    if sys.argv[1:] not in ([], ["--all-panel"]):
        raise SystemExit("usage: filter_markers.py [--all-panel]")
    selected = sample_ids(include_trios)
    expected_samples = ALL_PANEL_SAMPLES if include_trios else EXPECTED_SAMPLES
    unique_vectors = set()
    maf_count = 0
    any_population_count = 0
    population_counts = {pop: 0 for pop in POPS}
    unique_any_population = set()
    total = 0
    for chrom in range(1, 23):
        populations = {}
        for pop in POPS:
            path = DATA / f"genotypes_chr{chrom}_{pop}_r24_nr.b36_fwd.txt.gz"
            populations[pop] = read_population(path, selected, expected_samples[pop])
        marker_ids = set().union(*(set(data) for data in populations.values()))
        for marker in marker_ids:
            total += 1
            alleles = {data[marker][0] for data in populations.values() if marker in data}
            if len(alleles) != 1:
                raise ValueError(f"{marker}: allele pair differs between population files: {alleles}")
            vector = b"".join(populations[pop][marker][1] if marker in populations[pop]
                              else bytes([MISSING]) * expected_samples[pop] for pop in POPS)
            n0 = n1 = observed = 0
            passes_in_population = False
            offset = 0
            for pop in POPS:
                n_pop0 = n_pop1 = n_pop = 0
                for dosage in vector[offset:offset + expected_samples[pop]]:
                    if dosage != MISSING:
                        n_pop0 += 2 - dosage
                        n_pop1 += dosage
                        n_pop += 2
                offset += expected_samples[pop]
                if n_pop and min(n_pop0, n_pop1) / n_pop > 0.05:
                    population_counts[pop] += 1
                    passes_in_population = True
            for dosage in vector:
                if dosage != MISSING:
                    n0 += 2 - dosage
                    n1 += dosage
                    observed += 2
            if observed and min(n0, n1) / observed > 0.05:
                maf_count += 1
                unique_vectors.add(vector)
            if passes_in_population:
                any_population_count += 1
                unique_any_population.add(vector)
        for data in populations.values():
            del data
        print(f"chromosome {chrom}: processed {len(marker_ids)} marker IDs")
    print(f"markers processed: {total}")
    print(f"individuals used: {len(selected)}")
    print(f"markers with MAF > 0.05: {maf_count}")
    print(f"unique genotype vectors after MAF filter: {len(unique_vectors)}")
    print(f"markers with MAF > 0.05 in any one population: {any_population_count}")
    print(f"unique vectors after any-population MAF filter: {len(unique_any_population)}")
    for pop in POPS:
        print(f"markers with {pop} MAF > 0.05: {population_counts[pop]}")


if __name__ == "__main__":
    main()
