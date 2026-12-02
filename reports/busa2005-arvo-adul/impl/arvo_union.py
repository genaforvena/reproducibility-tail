#!/usr/bin/env python3
"""Deterministic three-sphere union volume from the paper's Section 2 method.

The surface of each sphere is mapped to the (t,s) plane by the stereographic
projection in Eq. (5). Intersections with neighboring spheres become circles
(Eq. (13)); exposed arcs are integrated with the Green formula in Eq. (12),
and the full-sphere term for an unbounded projected domain is Eq. (18).
"""
import math
import sys

PI = math.pi
N_QUAD = 16384  # even composite-Simpson panels per circular arc


def circle_for_neighbor(sphere, other):
    x, y, z, r = sphere
    X, Y, Z, R = other
    dx, dy = x - X, y - Y
    a = dx * dx + dy * dy + (z + r - Z) ** 2 - R * R
    b, c = 8.0 * r * r * dx, 8.0 * r * r * dy
    d = 4.0 * r * r * (dx * dx + dy * dy + (z - r - Z) ** 2 - R * R)
    if abs(a) < 1e-14:
        raise ValueError("stereographic boundary passes through the north pole")
    t0, s0 = -b / (2.0 * a), -c / (2.0 * a)
    radicand = (b * b + c * c - 4.0 * a * d) / (4.0 * a * a)
    if radicand <= 0.0:
        raise ValueError("non-positive projected intersection-circle radius")
    # Eq. (14): the arc follows positive (CCW) orientation for a<0,
    # and negative (clockwise) orientation for a>0.
    return (t0, s0, math.sqrt(radicand), 1.0 if a < 0.0 else -1.0)


def world_point(sphere, t, s):
    x, y, z, r = sphere
    den = t * t + s * s + 4.0 * r * r
    return (x + 4.0 * r * r * t / den,
            y + 4.0 * r * r * s / den,
            z + r - 8.0 * r**3 / den)


def circle_intersection_angles(c1, c2):
    x1, y1, r1, _ = c1
    x2, y2, r2, _ = c2
    dx, dy = x2 - x1, y2 - y1
    dist = math.hypot(dx, dy)
    if dist == 0.0 or dist >= r1 + r2 or dist <= abs(r1 - r2):
        return []
    base = math.atan2(dy, dx)
    alpha = math.acos(max(-1.0, min(1.0, (r1 * r1 + dist * dist - r2 * r2) / (2.0 * r1 * dist))))
    return [(base - alpha) % (2.0 * PI), (base + alpha) % (2.0 * PI)]


def arc_integrals(circle, start, end, r):
    t0, s0, radius, orient = circle
    # The intervals are collected counter-clockwise. For a clockwise boundary,
    # traverse that same arc from its end back to its start.
    begin, delta = (start, end - start) if orient > 0 else (end, start - end)
    panels = max(2, int(math.ceil(abs(delta) / (2.0 * PI) * N_QUAD)))
    if panels % 2:
        panels += 1
    sums = [0.0, 0.0, 0.0]
    for k in range(panels + 1):
        phi = begin + delta * k / panels
        t, s = t0 + radius * math.cos(phi), s0 + radius * math.sin(phi)
        numerator = radius * (t0 * math.cos(phi) + s0 * math.sin(phi) + radius)
        den = t * t + s * s + 4.0 * r * r
        weight = 1.0 if k in (0, panels) else (4.0 if k % 2 else 2.0)
        for power in (1, 2, 3):
            sums[power - 1] += weight * numerator / den**power
    scale = delta / panels / 3.0
    return [v * scale for v in sums]


def sphere_contribution(index, spheres):
    sphere = spheres[index]
    x, y, z, r = sphere
    neighbors = []
    for j, other in enumerate(spheres):
        if j == index:
            continue
        d = math.dist(sphere[:3], other[:3])
        if d + r <= other[3]:
            return 0.0  # this sphere is wholly contained in another
        if abs(r - other[3]) < d < r + other[3]:
            neighbors.append((j, circle_for_neighbor(sphere, other)))
    north = (x, y, z + r)
    unbounded = not any(math.dist(north, spheres[j][:3]) < spheres[j][3]
                        for j, _ in neighbors)
    total = 4.0 * PI * r**3 / 3.0 if unbounded else 0.0
    for n, (j, circle) in enumerate(neighbors):
        angles = []
        for m, (_, other_circle) in enumerate(neighbors):
            if m != n:
                angles.extend(circle_intersection_angles(circle, other_circle))
        angles.sort()
        unique = []
        for angle in angles:
            if not unique or abs(angle - unique[-1]) > 1e-12:
                unique.append(angle)
        if len(unique) > 1 and (unique[0] + 2.0 * PI - unique[-1]) < 1e-12:
            unique.pop()
        intervals = [(unique[k], unique[k + 1]) for k in range(len(unique) - 1)]
        if unique:
            intervals.append((unique[-1], unique[0] + 2.0 * PI))
        else:
            intervals = [(0.0, 2.0 * PI)]
        jx, jy, jr, _ = circle
        js = spheres[j]
        for start, end in intervals:
            mid = (start + end) / 2.0
            t, s = jx + jr * math.cos(mid), jy + jr * math.sin(mid)
            p = world_point(sphere, t, s)
            if any(math.dist(p, spheres[q][:3]) < spheres[q][3] - 1e-10
                   for q, _ in neighbors if q != j):
                continue
            j1, j2, j3 = arc_integrals(circle, start, end, r)
            total += (128.0 * r**7 / 3.0) * j3
            total += (2.0 * r**3 / 3.0) * j1
            total -= (8.0 * r**4 * (3.0 * z + 2.0 * r) / 3.0) * j2
    return total


def main(path):
    with open(path, encoding="ascii") as f:
        spheres = [tuple(map(float, line.split()[:4])) for line in f if line.strip()]
    value = sum(sphere_contribution(i, spheres) for i in range(len(spheres)))
    print("VALUE three_sphere_union_volume %.15f" % value)


if __name__ == "__main__":
    main(sys.argv[1])
