"""Blender 5.1 --background --factory-startup --python art/coast/trials.py

Optional arguments after -- select props. The pendulum is anchored at its hinge.
All other props sit on the XZ plane, with their front toward Godot +Z.
"""

import sys
from math import cos, pi, sin, tau
from pathlib import Path

from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.dont_write_bytecode = True
import build as b

origin = (0, 0, 0)
front = Vector((0, 0, 1))
copper, bronze, brass, bright = "cf6332", "8b3b26", "dd902e", "ffe594"
iron, steel, edge = "222332", "535267", "bbd2d1"
wine, red = "802034", "d6363f"


def disk(y, r, d, color, z=0, n=32):
    b.stick((0, y, z - d / 2), (0, y, z + d / 2), r, color, n)


def diamond(x, y, z, w, h, color, depth=0.015):
    b.slab([(x - w, y), (x, y + h), (x + w, y), (x, y - h)], z, depth, color)


def gong():
    # Carved two-foot stand. The suspension ropes sit on either side of the boss.
    for side in (-1, 1):
        x = side * 0.783
        b.box(x, 0.063, 0, 0.213, 0.126, 0.70, b.oak)
        for direction in (-1, 1):
            b.box(x, 0.077, 0.268 * direction, 0.22, 0.15, 0.044, brass)
            b.stick((x, 0.112, 0.258 * direction), (x, 0.545, 0), 0.04, b.wood, 6)
        b.rings(
            (x, 0, 0),
            b.up,
            [
                (0.123, 0.112),
                (0.262, 0.105),
                (0.32, 0.077),
                (1.99, 0.077),
                (2.054, 0.105),
                (2.211, 0.105),
                (2.268, 0.062),
            ],
            8,
            [b.wood, b.oak],
        )
        for y in (0.23, 0.366, 1.929, 2.023):
            b.stick((x, y, 0), (x, y + 0.037, 0), 0.098, b.gold)
        for y in (0.498, 1.808):
            diamond(x, y, 0.077, 0.041, 0.071, brass)
        b.orb((x, 2.298, 0), (0.084, 0.102, 0.084), b.gold, 8, 4)
        b.stick((side * 0.335, 2.24, 0), (side * 0.303, 1.83, 0.012), 0.021, b.bark)
        for i, tone in enumerate([b.rope, brass, b.rope]):
            b.box(side * (0.303 + i * 0.037), 2.149, 0, 0.032, 0.189, 0.191, tone)
    b.box(0, 2.148, 0, 1.8, 0.162, 0.173, b.oak)
    b.box(0, 2.236, 0, 1.8, 0.043, 0.175, brass)
    b.ornament(0, 2.173, 0.103, 0.171)

    y = 1.34
    b.rings(
        (0, y, 0),
        front,
        [(-0.103, 0.589), (-0.062, 0.654), (0.057, 0.654), (0.09, 0.613), (0.09, 0.582), (0.067, 0.565)],
        32,
        [copper, bronze],
    )
    for z, r, hue in (
        (0.091, 0.619, b.gold),
        (0.099, 0.555, bronze),
        (0.108, 0.512, copper),
        (0.115, 0.47, brass),
        (0.124, 0.412, "f3ae40"),
        (0.135, 0.333, b.gold),
    ):
        disk(y, r, 0.014, hue, z)
    for i in range(16):
        a = i * tau / 16
        x, h = 0.581 * sin(a), y + 0.581 * cos(a)
        b.stick((x, h, 0.092), (x, h, 0.112), 0.022, bright, 6)
        x, h = 0.44 * sin(a), y + 0.44 * cos(a)
        b.box(x, h, 0.126, 0.065, 0.065, 0.02, bright if i % 2 else bronze, pi / 4 - a)
    for outer, hue, z in ((0.395, bronze, 0.146), (0.355, bright, 0.158), (0.31, copper, 0.17)):
        b.slab(
            [
                (
                    sin(i * pi / 8) * outer * (0.58 if i % 2 else 1),
                    y + cos(i * pi / 8) * outer * (0.58 if i % 2 else 1),
                )
                for i in range(16)
            ],
            z,
            0.014,
            hue,
        )
    b.rings((0, y, 0.165), front, [(0, 0.19), (0.038, 0.185), (0.09, 0.143), (0.107, 0.09)], 16, b.gold)
    disk(y, 0.089, 0.012, bright, 0.273, 16)


def pendulum():
    # The arm runs down the negative Y axis. Rotate around local Z at the hinge.
    for sign in (-1, 1):
        b.box(0.088 * sign, -2.23, 0, 0.057, 4.46, 0.106, iron)
        b.box(0.11 * sign, -2.23, 0, 0.015, 4.46, 0.113, brass)
    for i in range(5):
        y = -0.39 - i * 0.823
        diamond(0, y, 0, 0.168, 0.304, steel, 0.116)
        for sign in (-1, 1):
            diamond(0, y, 0.061 * sign, 0.138, 0.26, iron)
            diamond(0, y, 0.071 * sign, 0.064, 0.137, brass)
            diamond(0, y, 0.081 * sign, 0.041, 0.103, red)
    disk(0, 0.208, 0.18, iron)
    disk(0, 0.148, 0.202, brass)
    disk(0, 0.104, 0.234, steel, 0, 8)
    center = -4.6
    disk(center, 0.61, 0.086, steel)
    # Swept teeth with a silvery cutting edge and dark root.
    for i in range(10):
        angle = i * tau / 10

        def point(r, offset, a=angle):
            return (r * sin(a + offset), center + r * cos(a + offset))

        b.slab(
            [
                point(0.478, -0.327),
                point(0.625, -0.32),
                point(0.806, 0.225),
                point(0.661, 0.19),
                point(0.53, 0.332),
            ],
            0,
            0.082,
            edge,
        )
        b.slab(
            [
                point(0.476, -0.296),
                point(0.578, -0.296),
                point(0.762, 0.178),
                point(0.624, 0.137),
                point(0.539, 0.281),
            ],
            0,
            0.105,
            iron,
        )
        x, y = point(0.547, 0)
        b.stick((x, y, -0.065), (x, y, 0.065), 0.026, b.gold, 6)
    disk(center, 0.486, 0.116, iron)
    disk(center, 0.453, 0.126, brass)
    disk(center, 0.415, 0.14, bronze)
    disk(center, 0.368, 0.154, iron)
    for sign in (-1, 1):
        for i in range(8):
            angle = tau * i / 8
            x, y = 0.392 * sin(angle), center + 0.392 * cos(angle)
            b.box(x, y, 0.079 * sign, 0.057, 0.057, 0.019, b.gold, pi / 4 - angle)
        # An open eye glows through the iron on either side of the blade.
        for w, h, z, tone in (
            (0.339, 0.195, 0.088, b.gold),
            (0.307, 0.16, 0.102, red),
            (0.222, 0.108, 0.113, "glow"),
        ):
            lens = [(w * cos(a * pi / 8), center + h * sin(a * pi / 8) ** 3) for a in range(16)]
            b.slab(lens, z * sign, 0.018, tone)
        diamond(0, center, 0.126 * sign, 0.066, 0.147, iron, 0.022)
        for d in (-1, 1):
            diamond(0, center + d * 0.253, 0.088 * sign, 0.049, 0.076, b.gold)


def loom():
    for x in (-2.35, 2.35):
        for z in (-1.85, 1.85):
            b.rings(
                (x, 0, z),
                b.up,
                [(0, 0.125), (0.165, 0.125), (0.32, 0.072), (3.12, 0.072), (3.25, 0.119)],
                8,
                [b.wood, b.oak],
            )
            for y in (0.214, 0.283, 2.961, 3.047, 3.124):
                b.stick((x, y, z), (x, y + 0.039, z), 0.092, brass if y < 1 else b.rope)
        b.stick((x, 3.25, -1.85), (x, 3.25, 1.85), 0.062, b.wood)
        for side in (-1, 1):
            b.stick((x, 3.23, side * 1.85), (x, 3.889, 0), 0.068, b.oak)
    b.stick((-2.35, 3.9, 0), (2.35, 3.9, 0), 0.056, b.wood)
    for side in (-1, 1):
        b.stick((-2.35, 3.225, 1.85 * side), (2.35, 3.225, 1.85 * side), 0.062, b.bark)
        for i in range(10):
            x = i * 0.5 - 2.5
            tone = red if i % 2 else wine
            # Each woven strip sags under its own weight between ridge and eave.
            for a, c, shade in (
                (0.0, 0.028, b.gold),
                (0.028, 0.052, b.cream),
                (0.052, 0.48, tone),
                (0.48, 0.5, copper),
            ):
                strip = []
                for j in range(7):
                    t = j / 6
                    y = 4 - 0.64 * t - 0.116 * sin(t * pi)
                    z = 2 * t * side
                    strip.append(
                        [(x + a, y, z), (x + c, y, z), (x + c, y - 0.028, z), (x + a, y - 0.028, z)]
                    )
                b.loft(strip, shade)
            b.slab(
                [(x, 3.36), (x + 0.5, 3.36), (x + 0.5, 3.194), (x + 0.25, 3.07), (x, 3.194)],
                side * 1.98,
                0.04,
                tone,
            )
            diamond(x + 0.25, 3.219, side * 2.001, 0.107, 0.096, b.gold)
            diamond(x + 0.25, 3.219, side * 2.013, 0.071, 0.064, b.sea)
            diamond(x + 0.25, 3.219, side * 2.024, 0.034, 0.031, b.cream)
            b.rings(
                (x + 0.25, 2.865, side * 1.966),
                b.up,
                [(0, 0.052), (0.113, 0.021), (0.146, 0.036), (0.18, 0.011), (0.227, 0.01)],
                6,
                [b.gold, bright],
            )
    for x in (-2.454, 2.454):
        b.slab(
            [(0, 3.991), (-1, 3.552), (-2, 3.336), (-2, 3.215), (2, 3.215), (2, 3.336), (1, 3.552)],
            abs(x),
            0.042,
            wine,
        )
        start = len(b.vertices) - 14
        b.yaw(pi / 2 if x > 0 else -pi / 2, start)
        start = len(b.vertices)
        diamond(0, 3.536, abs(x) + 0.031, 0.452, 0.233, b.gold)
        diamond(0, 3.536, abs(x) + 0.042, 0.377, 0.181, b.jade)
        b.ornament(0, 3.536, abs(x) + 0.053, 0.126)
        b.yaw(pi / 2 if x > 0 else -pi / 2, start)


def urn():
    azure, lapis, sky = "1b619d", "193b78", "43bec1"
    b.rings(
        origin,
        b.up,
        [
            (0, 0.21),
            (0.05, 0.225),
            (0.102, 0.181),
            (0.239, 0.295),
            (0.421, 0.338),
            (0.694, 0.338),
            (0.798, 0.275),
            (0.855, 0.169),
            (0.989, 0.144),
            (1.02, 0.212),
            (1.073, 0.214),
            (1.079, 0.16),
            (1.015, 0.124),
            (0.846, 0.121),
        ],
        20,
        [azure, "22588f", lapis, azure, "2263a1"],
    )
    for h, r, d, tone in (
        (0.023, 0.233, 0.034, b.gold),
        (0.31, 0.322, 0.026, sky),
        (0.391, 0.345, 0.032, b.gold),
        (0.422, 0.345, 0.276, lapis),
        (0.693, 0.345, 0.034, b.gold),
        (0.76, 0.307, 0.022, sky),
        (0.873, 0.172, 0.033, b.gold),
        (0.955, 0.157, 0.019, b.cream),
    ):
        b.stick((0, h, 0), (0, h + d, 0), r, tone, 20)
    b.rings(origin, b.up, [(1.034, 0.22), (1.098, 0.22), (1.1, 0.157), (1.069, 0.157)], 20, b.gold)
    for i in range(10):
        start = len(b.vertices)
        diamond(0, 0.558, 0.347, 0.108, 0.124, b.cream)
        diamond(0, 0.558, 0.357, 0.069, 0.089, sky)
        diamond(0, 0.558, 0.367, 0.036, 0.043, b.gold)
        b.yaw(tau * i / 10, start)
    for s in (-1, 1):
        path = [(0.163, 0.946), (0.286, 0.991), (0.357, 0.923), (0.344, 0.803), (0.281, 0.762)]
        for p, q in zip(path, path[1:]):
            b.stick((s * p[0], p[1], 0), (s * q[0], q[1], 0), 0.03, b.gold, 8)
        for x, y in path:
            b.orb((s * x, y, 0), (0.032, 0.032, 0.032), brass, 8, 3)


def obelisk():
    # Stepped octagonal plinth, four carved faces, and a separate amber keystone.
    turquoise, verdigris = "398286", "285b60"

    def tapered(steps, tone):
        sections = []
        for y, r in steps:
            k = r * 0.747
            sections.append(
                [
                    (x, y, z)
                    for x, z in ((r, k), (k, r), (-k, r), (-r, k), (-r, -k), (-k, -r), (k, -r), (r, -k))
                ]
            )
        b.loft(sections, tone)

    tapered(
        [(0, 0.675), (0.162, 0.675), (0.298, 0.572), (0.537, 0.572), (0.666, 0.473)], [b.jade, verdigris]
    )
    tapered([(0.296, 0.587), (0.338, 0.6), (0.402, 0.6), (0.427, 0.575)], brass)
    tapered([(0.626, 0.513), (0.694, 0.513)], b.gold)
    tapered([(0.691, 0.465), (4.16, 0.336)], [turquoise, b.jade])
    tapered([(4.112, 0.347), (4.234, 0.378), (4.303, 0.378)], brass)
    tapered([(4.305, 0.394), (4.412, 0.394), (4.539, 0.311)], b.jade)
    tapered([(4.533, 0.32), (4.605, 0.32), (4.954, 0.049)], [brass, b.gold])
    tapered([(4.905, 0.091), (5, 0.014)], "glow")
    for s in range(4):
        start = len(b.vertices)

        # Insets on the tapered stone follow its draft angle.
        def z(y):
            return 0.467 - (y - 0.691) * 0.0372

        def inlay(y, w, h, offset, color):
            path = [(0, y + h), (w, y), (0, y - h), (-w, y)]
            b.loft([[(x, d, z(d) + offset + k) for x, d in path] for k in (0, 0.014)], color)

        for side in (-1, 1):
            b.stick((0.31 * side, 0.699, z(0.699)), (0.216 * side, 4.132, z(4.132)), 0.016, b.gold, 5)
        inlay(2.83, 0.279, 1.256, 0.0, b.night)
        inlay(2.83, 0.241, 1.138, 0.015, b.gold)
        inlay(2.83, 0.208, 1.011, 0.03, b.jade)
        inlay(2.83, 0.163, 0.52, 0.045, "glow")
        inlay(2.83, 0.066, 0.352, 0.06, bronze)
        inlay(2.83, 0.035, 0.235, 0.075, b.night)
        for i in range(3):
            h = 0.994 + i * 0.32
            for d in (-1, 1):
                b.stick(
                    (0, h, z(h) + 0.01),
                    (0.218 * d, h + 0.203, z(h + 0.203) + 0.01),
                    0.021,
                    "glow" if i == 1 else brass,
                    5,
                )
        b.yaw(s * pi / 2, start)


if __name__ == "__main__":
    b.generate((gong, pendulum, loom, urn, obelisk))
