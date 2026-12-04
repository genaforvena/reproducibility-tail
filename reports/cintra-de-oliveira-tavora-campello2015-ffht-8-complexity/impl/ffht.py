"""Instrumented 8-point FFHT decomposition from de Oliveira et al., §3.3."""

MODULUS = 7


class Counter:
    def __init__(self):
        self.additions = 0
        self.multiplications = 0

    def add(self, a, b):
        self.additions += 1
        return (a + b) % MODULUS

    def sub(self, a, b):
        self.additions += 1
        return (a - b) % MODULUS

    def times_three(self, a):
        self.multiplications += 1
        return (3 * a) % MODULUS


def transform(values):
    """Return outputs and the operation counts in the paper's fast scheme.

    Section 3.3 defines the first layer as pairwise sums/differences, then
    S2(2)..S7(2) as six more sums/differences. Its final matrix uses two
    shared factors of 3 (4 is -3 mod 7; 6 is -1), and eight post-additions.
    """
    if len(values) != 8 or any(not isinstance(x, int) for x in values):
        raise ValueError("expected eight integer coefficients")
    x = [v % MODULUS for v in values]
    c = Counter()

    # First pre-addition layer, paper §3.3, equations preceding the second layer.
    s0 = c.sub(x[5], x[1])
    s1 = c.add(x[5], x[1])
    s2 = c.sub(x[6], x[2])
    s3 = c.add(x[6], x[2])
    s4 = c.sub(x[7], x[3])
    s5 = c.add(x[7], x[3])
    s6 = c.sub(x[0], x[4])
    s7 = c.add(x[0], x[4])

    # Second pre-addition layer, paper §3.3.
    t0 = s0
    t1 = s4
    t2 = c.sub(s5, s1)
    t3 = c.add(s5, s1)
    t4 = c.sub(s6, s2)
    t5 = c.add(s6, s2)
    t6 = c.sub(s7, s3)
    t7 = c.add(s7, s3)

    # Final matrix in §3.3. Pairwise outputs reuse two products, 3*t0 and
    # 3*t1; their 4 coefficients are the corresponding additive inverses.
    p0 = c.times_three(t0)
    p1 = c.times_three(t1)
    out = [
        c.add(t3, t7),
        c.add(p0, t4),
        c.sub(t6, t2),
        c.add(p1, t5),
        c.sub(t7, t3),
        c.sub(t4, p0),
        c.add(t2, t6),
        c.sub(t5, p1),
    ]
    return out, c.additions, c.multiplications


def main():
    # Deterministic non-symmetric input exercises all positions.
    values = [0, 1, 2, 3, 4, 5, 6, 0]
    result, additions, multiplications = transform(values)
    total = additions + multiplications
    print(f"INPUT {values}")
    print(f"OUTPUT {result}")
    print(f"COUNTS additions={additions} multiplications={multiplications} total={total}")
    print("VALUE Total arithmetic operations for proposed 8-point FFHT " + str(total))


if __name__ == "__main__":
    main()
