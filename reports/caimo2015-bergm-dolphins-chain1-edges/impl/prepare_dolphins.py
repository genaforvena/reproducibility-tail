"""Convert the canonical Lusseau GML copy into the paper's edge-list input."""

import re
import sys
from pathlib import Path


def convert(source: Path, target: Path) -> None:
    text = source.read_text(encoding="utf-8")
    nodes = [int(value) for value in re.findall(r"node\s*\[\s*id\s+(\d+)", text)]
    edge_blocks = re.findall(r"edge\s*\[([^]]+)\]", text)
    edges = [
        tuple(map(int, re.findall(r"(?:source|target)\s+(\d+)", block)))
        for block in edge_blocks
    ]
    if len(nodes) != 62 or len(edges) != 159 or any(len(edge) != 2 for edge in edges):
        raise ValueError(f"unexpected Dolphin graph: {len(nodes)} nodes, {len(edges)} edges")
    index = {node: i + 1 for i, node in enumerate(nodes)}
    normalized = [(index[u], index[v]) for u, v in edges]
    if any(u == v for u, v in normalized) or len({tuple(sorted(e)) for e in normalized}) != 159:
        raise ValueError("unexpected loops or duplicate undirected edges")
    target.write_text("".join(f"{u}\t{v}\n" for u, v in normalized), encoding="ascii")


if __name__ == "__main__":
    convert(Path(sys.argv[1]), Path(sys.argv[2]))
