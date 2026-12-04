"""Independent direct-matrix check against the transform matrix in §3.3."""

from ffht import MODULUS, transform


MATRIX = [
    [1, 1, 1, 1, 1, 1, 1, 1],
    [1, 4, 1, 0, 6, 3, 6, 0],
    [1, 1, 6, 6, 1, 1, 6, 6],
    [1, 0, 6, 4, 6, 0, 1, 3],
    [1, 6, 1, 6, 1, 6, 1, 6],
    [1, 3, 1, 0, 6, 4, 6, 0],
    [1, 6, 6, 1, 1, 6, 6, 1],
    [1, 0, 6, 3, 6, 0, 1, 4],
]


def main():
    # Equality on the eight basis vectors establishes equality of the full
    # linear transform over GF(7), independently of the instrumented count.
    for column in range(8):
        basis = [int(i == column) for i in range(8)]
        fast_basis, _, _ = transform(basis)
        direct_basis = [sum(a * b for a, b in zip(row, basis)) % MODULUS for row in MATRIX]
        if fast_basis != direct_basis:
            raise SystemExit(f"cross-check failed on basis vector {column}: fast={fast_basis}; matrix={direct_basis}")

    values = [0, 1, 2, 3, 4, 5, 6, 0]
    fast, additions, multiplications = transform(values)
    direct = [sum(a * b for a, b in zip(row, values)) % MODULUS for row in MATRIX]
    if fast != direct:
        raise SystemExit(f"cross-check failed on registered input: fast={fast}; matrix={direct}")
    if (additions, multiplications) != (22, 2):
        raise SystemExit(f"unexpected operation trace: {additions} additions, {multiplications} multiplications")
    print("CROSSCHECK pass: decomposition and paper matrix agree on all eight basis vectors over GF(7)")
    print(f"CROSSCHECK registered input: {fast} equals direct paper matrix {direct}")
    print("CROSSCHECK counts: 14 pre-additions + 8 post-additions + 2 shared multiplications")


if __name__ == "__main__":
    main()
