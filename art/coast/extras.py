"""Blender 5.1 --background --factory-startup --python art/coast/extras.py

Build checkpoint, market and inventory props with the coastal geometry helpers.
Pass a subset after -- to export individual GLBs.
"""

import sys
from math import cos, pi, sin, tau
from pathlib import Path

from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.dont_write_bytecode = True
import build as b

O = (0, 0, 0)


def bottle():
    # Open mouth, rolled glass lip and dark blue inner wall.
    blue = "3187c1"
    b.rings(
        O,
        b.up,
        [
            (0, 0.067),
            (0.016, 0.079),
            (0.286, 0.078),
            (0.302, 0.076),
            (0.35, 0.038),
            (0.42, 0.036),
            (0.425, 0.042),
            (0.444, 0.042),
            (0.45, 0.037),
            (0.45, 0.026),
            (0.398, 0.026),
            (0.31, 0.019),
        ],
        12,
        [
            blue,
            "469ed7",
            blue,
            "266bb5",
            "2a82bf",
            "65cde7",
            blue,
            "55b5dd",
            "368ed3",
            "257ab0",
            "6acedb",
            "3489c0",
        ],
    )
    b.rings(O, b.up, [(0.127, 0.08), (0.249, 0.08)], 12, b.cream)
    for h in (0.11, 0.255):
        b.stick((0, h, 0), (0, h + 0.013, 0), 0.081, b.sea, 12)
    for side in (-1, 1):
        # A drop of water on the label is all this bottle contains.
        b.slab(
            [
                (-0.029, 0.176),
                (-0.022, 0.193),
                (0, 0.23),
                (0.023, 0.193),
                (0.029, 0.176),
                (0.021, 0.159),
                (0, 0.15),
                (-0.021, 0.159),
            ],
            side * 0.081,
            0.008,
            blue,
        )
        b.box(-0.011, 0.178, side * 0.086, 0.01, 0.017, 0.003, "a9f5f9", -0.3)
    b.stick((0, 0.397, 0), (0, 0.401, 0), 0.025, b.night, 12)
    for a in (0.54, 4.01):
        for base, end in ((0.047, 0.094), (0.289, 0.305)):
            b.stick(
                (0.076 * cos(a), base, 0.076 * sin(a)),
                (0.076 * cos(a), end, 0.076 * sin(a)),
                0.005,
                "aff4ff",
            )


def sandal():
    def profile(y, w, d):
        points = []
        for i in range(24):
            t = tau * i / 24
            points.append(
                (0.102 * w * sin(t) * (1 - 0.184 * cos(t) + 0.104 * cos(t * 2)), y, 0.225 * d * cos(t))
            )
        return points

    b.loft([profile(0, 0.95, 0.97), profile(0.015, 1, 1), profile(0.025, 1, 1)], b.bark)
    b.loft([profile(0.024, 1, 1), profile(0.036, 1, 1), profile(0.043, 0.94, 0.96)], b.gold)
    b.loft([profile(0.042, 0.87, 0.9), profile(0.047, 0.87, 0.9)], "dd8128")

    # An arched leather strap with a brass buckle.
    def band(z):
        return [(0.095 * cos(t * pi / 12), 0.039 + 0.091 * sin(t * pi / 12), z) for t in range(13)] + [
            (0.082 * cos(t * pi / 12), 0.037 + 0.078 * sin(t * pi / 12), z) for t in reversed(range(13))
        ]

    b.loft([band(-0.131), band(-0.015)], "ffcd44")
    for z in (-0.131, -0.013):
        for i in range(12):
            b.stick(band(z)[i], band(z)[i + 1], 0.004, b.cream, 5)
    b.box(0, 0.133, -0.073, 0.059, 0.008, 0.059, b.cream)
    b.box(0, 0.138, -0.073, 0.043, 0.008, 0.043, b.sea)
    b.box(0, 0.143, -0.073, 0.021, 0.008, 0.021, b.gold)


def onion():
    b.rings(
        O,
        b.up,
        [
            (0.008, 0.037),
            (0.033, 0.086),
            (0.073, 0.126),
            (0.133, 0.141),
            (0.192, 0.121),
            (0.225, 0.069),
            (0.261, 0.029),
            (0.283, 0.026),
        ],
        14,
        ["a13858", "b83263", "d34572", "b7345d", "9d2854", "9b2f64", "c85c80"],
    )
    for i in range(8):
        a = i * pi / 4
        b.stick(
            (0.016 * sin(a), 0.021, 0.016 * cos(a)),
            (0.037 * sin(a), 0.003, 0.037 * cos(a)),
            0.007,
            b.rope,
            5,
            0.003,
        )
    for i in range(3):
        a = tau * i / 3
        b.stick(
            (0, 0.263, 0),
            (0.054 * sin(a), 0.324 + 0.026 * cos(a), 0.054 * cos(a)),
            0.016,
            [b.leaf, b.sunleaf, b.shadowleaf][i],
            5,
            0.004,
        )


def shell():
    # Fan ribs radiate from the hinge. Two thin pink stripes follow the scalloped edge.
    for i in range(11):
        for s in (-1, 1):
            layers = []
            for u in (0, 0.34, 0.68, 0.77, 0.90, 0.94, 1):
                edge = []
                for v in (0, s * 0.5):
                    a = (i - 5 + v) * 0.215
                    radius = 0.017 + u * (0.206 + 0.101 * cos(a) + (0.017 if v == 0 else 0))
                    h = 0.009 + 0.093 * sin(u * pi * 0.91) * cos(a * 0.74) + (0.026 * u if v == 0 else 0)
                    edge.append(Vector((0.79 * radius * sin(a), h, 0.145 - radius * cos(a))))
                layers.append([edge[0], edge[1], edge[1] - b.up * 0.009, edge[0] - b.up * 0.009])
            b.loft(
                layers,
                [
                    color
                    for color in (b.cream, "ffbf9b", "f28473", b.cream, "ed755a", "fbc2a5")
                    for _ in range(4)
                ],
            )
    b.box(0, 0.015, 0.144, 0.134, 0.03, 0.048, b.cream)


def can():
    # Rounded sardine tin and stamped fish, horizontal in the inventory view.
    def outline(y, scale):
        return [
            (scale * (0.055 * cos(t * pi / 6) + dx), y, scale * (0.055 * sin(t * pi / 6) + dz))
            for k, (dx, dz) in enumerate(
                ((0.12, 0.053), (-0.12, 0.053), (-0.12, -0.053), (0.12, -0.053))
            )
            for t in range(3 * k, 3 * k + 4)
        ]

    b.loft([outline(0, 0.98), outline(0.017, 1), outline(0.089, 1), outline(0.105, 0.98)], "c1c8c5")
    b.loft([outline(0.018, 1.015), outline(0.088, 1.015)], b.clay)
    b.loft([outline(0.105, 0.93), outline(0.108, 0.93)], b.gold)
    b.loft([outline(0.108, 0.88), outline(0.11, 0.88)], b.sea)
    b.orb((0, 0.112, 0), (0.082, 0.005, 0.034), b.cream, 12, 4)
    b.loft([[(-0.061, h, 0), (-0.105, h, -0.038), (-0.105, h, 0.038)] for h in (0.11, 0.115)], b.cream)
    b.stick((0.049, 0.115, 0), (0.049, 0.119, 0), 0.008, b.jade, 6)
    b.orb((0.116, 0.118, 0), (0.027, 0.011, 0.019), "dedacf", 10, 4)
    b.orb((0.121, 0.126, 0), (0.014, 0.005, 0.01), b.jade, 8, 4)


def flag():
    b.rings(O, b.up, [(0, 0.16), (0.067, 0.16), (0.122, 0.108), (0.21, 0.062)], 8, b.sand)
    b.stick((0, 0.196, 0), (0, 2.347, 0), 0.035, b.wood, 10)
    for y in (0.22, 1.56, 2.29):
        b.stick((0, y, 0), (0, y + 0.043, 0), 0.043, b.gold)
    b.orb((0, 2.352, 0), (0.052, 0.048, 0.052), b.gold)

    cloth_start = len(b.vertices)

    def fabric(x, y):
        return Vector((x, y + 0.046 * sin(5 * x + 0.52) - 0.091 * x, 0.074 * sin(8 * x)))

    # Construct a closed, rippling bicolour mesh. Trace the pentagram on both faces.
    layers = []
    for i in range(31):
        x = i / 30
        layers.append(
            [
                fabric(x, y) + Vector((0, 0, d))
                for y, d in ((1.59, -0.006), (2.255, -0.006), (2.255, 0.006), (1.59, 0.006))
            ]
        )
    b.loft(layers, "c42733")
    points = [
        Vector((0.5 + 0.158 * sin(tau * i / 5), 1.925 + 0.158 * cos(tau * i / 5))) for i in range(5)
    ]
    for i, p in enumerate(points):
        q = points[(i + 2) % 5]
        for j in range(8):
            a = p.lerp(q, j / 8)
            c = p.lerp(q, (j + 1) / 8)
            for side in (-1, 1):
                offset = Vector((0, 0, 0.011 * side))
                b.stick(fabric(*a) + offset, fabric(*c) + offset, 0.013, "00643b", 6)

    def wave(obj):
        # The sine and cosine modes carry the cloth and embroidery together.
        obj.shape_key_add(name="Basis")
        for phase, name in ((0, "Swell"), (pi / 2, "Trough")):
            shape = obj.shape_key_add(name=name, from_mix=False)
            for point in shape.data[cloth_start:]:
                x = point.co.x
                point.co.y += 0.13 * x * sin(8 * x + phase)
                point.co.z += 0.061 * x * cos(5 * x + phase)
            for frame in range(0, 49, 4):
                shape.value = 0.5 + 0.5 * sin(tau * frame / 48 - phase)
                shape.keyframe_insert(data_path="value", frame=frame)
        obj.data.shape_keys.animation_data.action.name = "Wave_loop"

    return wave


def fountain():
    # Moroccan zellij band with alternating gold and turquoise diamond inlays.
    teal = "32acaa"
    n = 24

    def rim(r, y, d, h, colors):
        for i in range(n):
            t, u = tau * i / n, tau * (i + 1) / n
            section = [(sin(a) * x, cos(a) * x) for a, x in ((t, r), (u, r), (u, r - d), (t, r - d))]
            b.loft([[(x, v, z) for x, z in section] for v in (y, y + h)], colors[i % len(colors)])

    b.rings(O, b.up, [(0, 1), (0.065, 1), (0.13, 0.947), (0.184, 0.934)], 24, b.clay)
    b.rings(O, b.up, [(0.15, 0.88), (0.185, 0.87)], 24, b.sea)
    rim(0.94, 0.134, 0.161, 0.214, [teal, b.jade])
    rim(0.966, 0.339, 0.205, 0.065, [b.cream, b.sand])
    rim(0.941, 0.403, 0.157, 0.032, [b.sea, teal])
    for i in range(n):
        t = (i + 0.5) * tau / n
        start = len(b.vertices)
        b.box(0, 0.24, 0.936, 0.126, 0.126, 0.024, b.cream if i % 2 else b.gold, pi / 4)
        b.box(0, 0.24, 0.95, 0.079, 0.079, 0.013, b.sea, pi / 4)
        b.yaw(t, start)
    b.rings(
        O,
        b.up,
        [
            (0.168, 0.278),
            (0.26, 0.278),
            (0.305, 0.139),
            (0.75, 0.113),
            (0.836, 0.244),
            (0.883, 0.41),
            (0.959, 0.476),
            (0.96, 0.383),
            (0.911, 0.294),
            (0.908, 0.081),
        ],
        12,
        [b.sea, teal],
    )
    rim(0.486, 0.947, 0.091, 0.026, [b.gold])
    for y, r in ((0.263, 0.268), (0.706, 0.139)):
        b.stick((0, y, 0), (0, y + 0.031, 0), r, b.gold, 12)
    b.rings(O, b.up, [(0.905, 0.14), (1.046, 0.116), (1.134, 0.078), (1.162, 0.047)], 12, b.jade)
    b.orb((0, 1.191, 0), (0.069, 0.068, 0.069), b.gold)
    for i in range(4):
        d = Vector((sin(i * pi / 2), 0, cos(i * pi / 2)))
        b.stick((0, 1.089, 0), b.up * 1.089 + d * 0.222, 0.031, b.gold)
        b.stick(b.up * 1.089 + d * 0.222, b.up * 1.044 + d * 0.222, 0.036, b.gold)


def basket():
    b.rings(
        O, b.up, [(0, 0.233), (0.027, 0.26), (0.264, 0.359), (0.272, 0.315), (0.218, 0.276)], 20, b.oak
    )
    for i in range(8):
        h = 0.034 + i * 0.029
        r = 0.274 + 0.012 * i
        b.rings(
            O,
            b.up,
            [(h, r), (h + 0.018, r + 0.004), (h + 0.023, r - 0.006), (h + 0.02, r - 0.035)],
            20,
            [b.rope, b.wood] if i % 2 else [b.wood, b.rope],
        )
    for i in range(10):
        d = Vector((sin(i * tau / 10), 0, cos(i * tau / 10)))
        b.stick(0.265 * d + b.up * 0.019, 0.354 * d + b.up * 0.263, 0.011, b.rope, 5)
    b.rings(O, b.up, [(0.25, 0.371), (0.277, 0.373), (0.283, 0.31), (0.26, 0.293)], 20, b.rope)
    # Oranges fill the basket in three visible layers.
    for count, r, y in ((8, 0.219, 0.29), (4, 0.104, 0.384), (1, 0, 0.481)):
        for i in range(count):
            a = tau * i / count + y
            c = Vector((r * cos(a), y + b.rng.uniform(-0.013, 0.013), r * sin(a)))
            b.orb(c, (0.083, 0.082, 0.083), b.rng.choice(["ff8c13", "ef7417", "f59522"]), 8, 4)
            b.stick(c + b.up * 0.076, c + b.up * 0.09, 0.007, b.shadowleaf, 5)
            if i % 2:
                b.orb(c + b.up * 0.079 + Vector((0.031, 0, 0)), (0.046, 0.009, 0.021), b.leaf, 6, 3)


if __name__ == "__main__":
    b.generate((bottle, sandal, onion, shell, can, flag, fountain, basket))
