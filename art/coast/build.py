"""Blender 5.1 --background --factory-startup --python art/coast/build.py
Optional arguments after -- are individual asset names to rebuild.
Coordinates below use Godot metres (Y up, Z toward the viewer).
"""

import math
import random
import sys
from math import cos, pi, sin, tau
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

OUT = Path(__file__).resolve().parents[2] / "assets" / "coast"
OUT.mkdir(parents=True, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
rng = random.Random()
up = Vector((0, 1, 0))
cream, sand, mud, clay = "ffe6b6", "eab87c", "bd7755", "a3492e"
night, sea, jade, gold = "102d32", "226e71", "11484f", "ffb644"
bark, rope, wood, oak = "53312a", "d59357", "945739", "713f2f"
leaf, sunleaf, shadowleaf = "59843a", "97ad40", "266043"


def shader(name, glow=False):
    m = bpy.data.materials.new(name)
    tree = m.node_tree
    color = tree.nodes.new("ShaderNodeVertexColor")
    color.layer_name = "Pigment"
    bsdf = tree.nodes.get("Principled BSDF")
    bsdf.inputs["Roughness"].default_value = 0.84
    tree.links.new(color.outputs["Color"], bsdf.inputs["Base Color"])
    if glow:
        bsdf.inputs["Emission Color"].default_value = (1, 0.46, 0.07, 1)
        bsdf.inputs["Emission Strength"].default_value = 2.2
    return m


paint = shader("Paint")
light = shader("Flame", True)
vertices, faces, colors = [], [], []


def linear(t):
    return t / 12.92 if t <= 0.04045 else ((t + 0.055) / 1.055) ** 2.4


def mesh(points, polys, tone):
    start = len(vertices)
    vertices.extend((x, -z, y) for x, y, z in points)
    for i, p in enumerate(polys):
        faces.append(tuple(start + n for n in p))
        hue = tone[i % len(tone)] if isinstance(tone, list) else tone
        colors.append(hue)


def loft(layers, tone):
    n = len(layers[0])
    sides = [
        (j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i)
        for j in range(len(layers) - 1)
        for i in range(n)
    ]
    caps = [tuple(reversed(range(n))), tuple(range((len(layers) - 1) * n, len(layers) * n))]
    mesh([p for layer in layers for p in layer], sides + caps, tone)


def slab(path, z, depth, color):
    loft([[(x, y, layer) for x, y in path] for layer in (z - depth / 2, z + depth / 2)], color)


def box(x, y, z, w, h, d, color, tilt=0):
    slab(
        [
            (x + a * w * cos(tilt) - b * h * sin(tilt), y + b * h * cos(tilt) + a * w * sin(tilt))
            for a, b in ((-0.5, -0.5), (0.5, -0.5), (0.5, 0.5), (-0.5, 0.5))
        ],
        z,
        d,
        color,
    )


def rings(origin, axis, levels, n, color, twist=0):
    a = Vector(axis).normalized()
    u = a.orthogonal().normalized()
    v = a.cross(u)
    layers = []
    for j, (length, r) in enumerate(levels):
        center = Vector(origin) + a * length
        angles = [tau * i / n + twist * j for i in range(n)]
        layers.append([center + r * (cos(t) * u + sin(t) * v) for t in angles])
    loft(layers, color)


def stick(p, q, r, color, n=8, end=None):
    axis = Vector(q) - Vector(p)
    rings(p, axis, [(0, r), (axis.length, r if end is None else end)], n, color)


def orb(center, size, color, n=10, steps=5, rough=0):
    layers = []
    for j in range(steps + 1):
        t = pi * (0.03 + 0.94 * j / steps)
        layer = []
        for i in range(n):
            a = tau * (i + 0.35 * (j % 2)) / n
            f = 1 + rng.uniform(-rough, rough)
            layer.append(
                Vector(center)
                + f * Vector((cos(a) * sin(t) * size[0], -cos(t) * size[1], sin(a) * sin(t) * size[2]))
            )
        layers.append(layer)
    loft(layers, color)


def ornament(x, y, z, r):
    for i, (size, color) in enumerate(((1, night), (0.85, gold), (0.69, sea), (0.38, cream))):
        path = []
        for j in range(16):
            a = j * pi / 8
            d = size * r * (0.62 if j % 2 else 1)
            path.append((x + d * sin(a), y + d * cos(a)))
        slab(path, z + 0.015 * i, 0.024, color)


def opening(x, y, r, side):
    # The inner curve flares slightly before narrowing toward the peak.
    pts = [(x + side * r, 0), (x + side * r, y)]
    for i in range(1, 10):
        a = i * pi / 18
        pts.append(
            (x + side * r * cos(a) * (1 + 0.23 * sin(a)), y + r * (0.85 * sin(a) + 0.3 * (1 - cos(a))))
        )
    return pts


def border(x, y, r, w, z, d, color):
    for s in (-1, 1):
        inner = opening(x, y, r, s)
        outer = opening(x, y, r + w, s)
        for i in range(len(inner) - 1):
            hue = color[i % len(color)] if isinstance(color, list) else color
            slab([inner[i], outer[i], outer[i + 1], inner[i + 1]], z, d, hue)


def mosaic(x, y, z, width, count):
    size = width / count
    box(x, y, z, width, size * 1.22, 0.04, jade)
    for i in range(count):
        cx = x - width / 2 + (i + 0.5) * size
        box(cx, y, z + 0.024, size * 0.96, size * 0.96, 0.016, cream if i % 2 else sea)
        box(cx, y, z + 0.035, size * 0.58, size * 0.58, 0.014, sea if i % 2 else gold, pi / 4)
        if i % 4 == 0:
            box(cx, y, z + 0.045, size * 0.26, size * 0.26, 0.01, clay)


def gate(w, h, depth, villa=False):
    r, y = 1.51, 2.78
    for side in (-1, 1):
        pts = opening(0, y, r, side) + [(0, h - 0.039), (side * w / 2, h - 0.039), (side * w / 2, 0)]
        slab(pts, 0, depth, sand)
        x = side * (w / 2 - 0.32)
        box(x, (h - 0.05) / 2, 0, 0.42, h - 0.05, depth + 0.07, mud)
        for k in range(4):
            box(x, k * 0.26 + 0.13, 0, 0.49, 0.246, depth + 0.14, clay if k == 0 else mud)
        for k in range(3):
            box(x, h - 0.15 * k - 0.45, 0, 0.56 - 0.06 * k, 0.13, depth + 0.16 - 0.03 * k, cream)
        for k in range(2):
            box(1.79 * side, 2.72 - 0.105 * k, 0, 0.56 - 0.08 * k, 0.095, depth + 0.23, cream)
    f = depth / 2
    border(0, y, r, 0.11, 0, depth + 0.095, jade)
    border(0, y, r + 0.11, 0.27, 0, depth + 0.075, [cream, clay])
    border(0, y, r + 0.38, 0.055, 0, depth + 0.12, gold)
    for i in (-1, 1):
        ornament(1.95 * i, 4.18, f + 0.07, 0.37)
    mosaic(0, h - 0.16, f + 0.055, w - 0.28, 24)
    box(0, h - 0.03, 0, w, 0.06, depth + 0.2, clay)
    if villa:
        ornament(0, 5.02, f + 0.07, 0.41)


def arch():
    gate(6, 5, 0.76)


def window(x, y, z, s=1):
    def panel(dx, dy, dz, w, h, d, c):
        box(x + dx * s, y + dy * s, z + dz * s, w * s, h * s, d * s, c)

    panel(0, 0, 0.047, 1.12, 1.55, 0.1, mud)
    panel(0, 0, 0.102, 1, 1.45, 0.05, cream)
    panel(0, 0, 0.135, 0.86, 1.28, 0.04, night)
    for sign in (-1, 1):
        panel(0.58 * sign, 0, 0.15, 0.25, 1.26, 0.075, sea)
        for j in range(7):
            panel(0.58 * sign, 0.5 - j * 0.16, 0.195, 0.214, 0.113, 0.033, jade)
        panel(0.18 * sign, 0, 0.163, 0.046, 1.28, 0.032, jade)
        panel(0.38 * sign, 0, 0.16, 0.036, 1.28, 0.04, sea)
    for j in range(3):
        panel(0, 0.36 - j * 0.36, 0.16, 0.85, 0.05, 0.056, sea)
    panel(0, -0.805, 0.15, 1.32, 0.13, 0.36, clay)
    panel(0, 0.815, 0.15, 1.37, 0.12, 0.36, sea)
    panel(0, 0.905, 0.16, 1.46, 0.06, 0.4, clay)


def door(x, z):
    r, y = 0.75, 1.67
    for s in (-1, 1):
        slab(opening(x, y, r, s) + [(x, 0)], z + 0.03, 0.1, jade)
        for j in range(5):
            dx = 0.075 + j * 0.15
            height = y + 0.91 * math.sqrt(1 - (dx / 0.794) ** 2)
            box(x + s * dx, height * 0.5, z + 0.09, 0.139, height, 0.044, [sea, jade, "275b60"][j % 3])
        for v in (0.34, 1.37):
            box(x + s * 0.39, v, z + 0.13, 0.69, 0.095, 0.055, night)
            for t in (0.12, 0.59):
                stick((x + s * t, v, z + 0.16), (x + s * t, v, z + 0.186), 0.024, gold)
        ornament(x + s * 0.264, 0.89, z + 0.128, 0.13)
        orb((x + s * 0.264, 0.89, z + 0.185), (0.047, 0.045, 0.055), gold)
    border(x, y, r, 0.16, z + 0.082, 0.21, [cream, sand])
    border(x, y, r + 0.16, 0.06, z + 0.08, 0.17, mud)
    box(x, 0.045, z + 0.23, 2.07, 0.09, 0.48, sand)
    ornament(x, 2.982, z + 0.045, 0.235)


def plaster(x, w, h, d, tone):
    f = d / 2
    box(x, (h - 0.09) / 2, 0, w - 0.18, h - 0.09, d - 0.04, tone)
    for s in (-1, 1):
        for i in range(int(h / 0.42)):
            if rng.random() < 0.55:
                box(x + s * (w / 2 - 0.21), 0.24 + 0.4 * i, 0, 0.27, 0.354, d + 0.022, mud)
    for y, size, c in (
        (0.19, 0.38, mud),
        (0.413, 0.067, clay),
        (h - 0.31, 0.125, mud),
        (h - 0.16, 0.19, cream),
        (h - 0.045, 0.09, clay),
    ):
        box(x, y, 0, w, size, d + 0.1, c)
    for _ in range(int(w * 5)):
        px, py = rng.uniform(-w / 2 + 0.24, w / 2 - 0.24), rng.uniform(0.55, h - 0.65)
        if abs(px) > 0.98:
            box(
                x + px,
                py,
                f - 0.02,
                rng.uniform(0.09, 0.31),
                rng.uniform(0.035, 0.11),
                0.012,
                rng.choice([mud, sand]),
            )
    mosaic(x, h - 0.51, f, w - 0.16, round(w / 0.21))
    for i in range(int(w / 0.5)):
        box(x - w / 2 + 0.25 + i * 0.5, h - 0.278, f + 0.093, 0.116, 0.17, 0.24, oak)


def house():
    plaster(0, 6, 4.22, 4.62, sand)
    door(0, 2.30)
    for side in (-1, 1):
        window(1.91 * side, 2.19, 2.30, 0.91)
    for s in (-1, 1):
        for i in range(8):
            box(-2.65 + i * 0.75, 4.41, s * 2.03, 0.4, 0.38, 0.4, sand)
        for i in range(4):
            box(s * 2.65, 4.41, i * 0.82 - 1.23, 0.4, 0.38, 0.4, sand)
        start = len(vertices)
        window(0, 2.28, 2.90)
        yaw(s * pi / 2, start)
        start = len(vertices)
        window(1.73 * s, 2.28, 2.29)
        yaw(pi, start)


def yaw(angle, start):
    for idx in range(start, len(vertices)):
        x, y, z = vertices[idx]
        vertices[idx] = (x * cos(angle) - y * sin(angle), y * cos(angle) + x * sin(angle), z)


def villa():
    gate(6, 5.8, 3.71, True)
    for side in (-1, 1):
        x = 4.48 * side
        plaster(x, 3.04, 6.76, 3.79, "db915d")
        window(x, 1.95, 1.88, 1.06)
        window(x, 4.85, 1.88, 1.12)
        box(x, 3.36, 0, 3.04, 0.19, 3.99, sea)
        for level in (1.95, 4.85):
            start = len(vertices)
            window(0, level, 5.905)
            yaw(side * pi / 2, start)
            start = len(vertices)
            window(x, level, 1.88)
            yaw(pi, start)
        for j in (-1, 0, 1):
            for s in (-1, 1):
                box(x + 0.99 * j, 6.96, s * 1.64, 0.48, 0.42, 0.44, sand)
                box(x + 0.99 * j, 7.265, s * 1.64, 0.29, 0.19, 0.35, cream)
        for s in (-1, 1):
            box(x + s * 1.15, 6.96, 0, 0.45, 0.42, 0.46, sand)
            box(x + s * 1.15, 7.265, 0, 0.31, 0.19, 0.38, cream)
    rings(
        (0, 5.8, 0),
        up,
        [(0, 1.81), (0.22, 1.81), (0.54, 1.58), (0.9, 1.12), (1.21, 0.46), (1.29, 0.094)],
        20,
        [sea, jade],
    )
    rings((0, 7.05, 0), up, [(0, 0.125), (0.2, 0.09), (0.45, 0.016)], 10, gold)
    orb((0, 7.28, 0), (0.132, 0.129, 0.132), gold)


def pier():
    for x in (-1.57, 1.57):
        box(x, 0.109, 0, 0.32, 0.218, 2.94, bark)
    for i in range(10):
        z = -1.35 + i * 0.3
        w = rng.uniform(3.88, 4.0)
        box(0, 0.284, z, w, 0.132, 0.286, rng.choice([oak, wood, rope, "ad6844"]))
        for x in (-1.57, 1.57):
            stick((x, 0.34, z), (x, 0.354, z), 0.036, night, 6)
        for _ in range(3):
            x = rng.uniform(-1.4, 1.4)
            box(x, 0.349, z + rng.choice([-0.07, 0.07]), rng.uniform(0.15, 0.69), 0.004, 0.016, oak)
    for x in (-1.79, 1.79):
        for z in (-1.27, 1.27):
            stick((x, 0, z), (x, 0.223, z), 0.16, oak, 9)


def sign():
    for x in (-0.85, 0.85):
        box(x, 0.95, -0.095, 0.13, 1.90, 0.13, oak, -0.032)
        for j in range(3):
            stick((x, 0.22 + j * 0.061, -0.095), (x, 0.27 + j * 0.061, -0.095), 0.111, rope, 8)
    box(0, 1.55, 0.02, 2.54, 1.05, 0.16, wood)
    box(0, 1.55, 0.095, 2.4, 0.9, 0.05, jade)
    for x in (-1.225, 1.225):
        for y in (1.07, 2.03):
            stick((x, y, 0.10), (x, y, 0.117), 0.021, gold)


def crate():
    box(0, 0.5, 0, 0.864, 0.87, 0.864, oak)
    for a in (-1, 1):
        for i in range(5):
            shade = [rope, wood, "bc7448", "ad6544", wood][i]
            box(0.168 * (i - 2), 0.5, a * 0.434, 0.155, 0.846, 0.036, shade)
            box(a * 0.434, 0.5, 0.168 * (i - 2), 0.036, 0.846, 0.155, shade)
            box(0.168 * (i - 2), 0.5 + a * 0.434, 0, 0.155, 0.036, 0.846, shade)
        for b in (-1, 1):
            box(a * 0.437, 0.5 + b * 0.437, 0, 0.126, 0.126, 1, wood)
            box(a * 0.437, 0.5, b * 0.437, 0.126, 1, 0.126, rope)
            box(0, 0.5 + a * 0.437, b * 0.437, 1, 0.126, 0.126, rope)
            for c in (-1, 1):
                stick(
                    (a * 0.437, 0.5 + b * 0.437, c * 0.49),
                    (a * 0.437, 0.5 + b * 0.437, c * 0.502),
                    0.023,
                    bark,
                )
        box(0, 0.5, a * 0.472, 0.143, 0.99, 0.053, rope, a * pi / 4)
        stick((a * 0.463, 0.16, -0.34), (a * 0.463, 0.84, 0.34), 0.043, rope, 4)


def palm():
    # Tapering bark cuffs and individually folded, segmented date palm fronds.
    def trunk(t):
        return Vector((0.61 * sin(t * 3), t * 4.74, -0.27 * t * t))

    for i in range(16):
        t = i / 16
        a, b = trunk(t), trunk(t + 0.063)
        radius = 0.26 - 0.124 * t
        stick(a, b, radius, [bark, oak, "915434"][i % 3], 9, radius * 0.85)
        stick(a, a.lerp(b, 0.27), radius * 1.06, wood, 9, radius * 0.87)
    crown = trunk(1)
    for j in range(15):
        angle = tau * j * 0.38197
        d = Vector((sin(angle), 0, cos(angle)))
        across = d.cross(up)
        length = 2.72 - 0.59 * j / 14
        height = 0.66 + j * 0.192
        droop = 2.61 + 0.12 * sin(j)

        def spine(t, d=d, length=length, height=height, droop=droop):
            return crown + d * t * length + up * (height * t - droop * t * t)

        frond_color = [shadowleaf, leaf, "427934", "377b47", sunleaf][j // 3]
        for i in range(8):
            a, b = i / 8, (i + 1) / 8
            p, q = spine(a), spine(b)
            stick(p, q, 0.043 * (1 - 0.7 * a), frond_color, 3)
            for s in (-1, 1):
                w = s * across * (0.088 + 0.32 * sin(pi * (a + 0.06)))
                p1 = p + w + d * 0.18 - up * 0.15
                p2 = q + w * 0.72 + d * 0.13 - up * 0.13
                tint = frond_color if s > 0 else [shadowleaf, leaf][j // 9]
                loft([[p, p1, p2, q], [k - up * 0.016 for k in (p, p1, p2, q)]], tint)
    for i in range(6):
        a = tau * i / 6
        orb(
            crown + Vector((0.245 * sin(a), -0.22, 0.245 * cos(a))),
            (0.169, 0.19, 0.169),
            [oak, wood],
            7,
            4,
        )


def rock():
    orb(
        (0, 0.78, 0),
        (0.974, 0.71, 0.881),
        ["897064", "ae8265", "88766c", "99816f", "987565"],
        9,
        4,
        0.11,
    )


def stalactite():
    rings(
        (0, 0, 0),
        up,
        [(0, 0.015), (0.54, 0.095), (1.18, 0.213), (1.73, 0.294), (2, 0.44)],
        8,
        ["534854", "6b5656", "827375", "796268"],
        0.127,
    )
    for i in range(4):
        a = i * 1.571
        x, z = 0.25 * sin(a), 0.25 * cos(a)
        stick((x, 1.99, z), (x * 1.24, 1.06 + 0.35 * cos(i), z * 1.25), 0.18, "655661", 6, 0.012)


def crystal():
    for i in range(6):
        a = tau * i / 5
        v = up if i == 5 else Vector((0.56 * cos(a), 1, 0.56 * sin(a)))
        h = 1.5 if i == 5 else rng.uniform(0.45, 1)
        r = 0.215 if i == 5 else 0.155
        rings(
            (0, 0.095 if i != 5 else 0, 0),
            v,
            [(0, r), (h * 0.76, r * 0.88), (h, 0.008)],
            5,
            [jade, "34859c", "36baba", "89f9eb", "66e0bb", "3dc8be", cream],
        )


def lantern():
    rings((0, 0, 0), up, [(0, 0.148), (0.048, 0.155), (0.08, 0.12), (0.096, 0.145)], 8, jade)
    rings((0, 0.096, 0), up, [(0, 0.109), (0.236, 0.109), (0.3, 0.144)], 8, "glow")
    rings((0, 0.395, 0), up, [(0, 0.163), (0.035, 0.16), (0.1, 0.083), (0.144, 0.029)], 8, jade)
    for j in range(8):
        a = tau * j / 8
        x, z = 0.124 * cos(a), 0.124 * sin(a)
        stick((x, 0.09, z), (x, 0.41, z), 0.013, gold, 5)
    orb((0, 0.562, 0), (0.044, 0.038, 0.044), gold)


def heart():
    path = []
    for i in range(48):
        t = tau * i / 48
        path.append(
            (
                0.3 * sin(t) ** 3,
                0.319 + 0.0187 * (13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t)),
            )
        )
    slab(path, 0, 0.099, clay)
    for side in (-1, 1):
        slab([(x * 0.93, 0.3 + (y - 0.3) * 0.93) for x, y in path], 0.051 * side, 0.021, "e83447")
        box(-0.15, 0.421, 0.072 * side, 0.045, 0.067, 0.02, "ffb5b0", -0.6)


def key():
    for i in range(12):
        t, u = tau * i / 12, tau * (i + 1) / 12
        slab(
            [
                (r * cos(a), 0.418 + r * sin(a))
                for r, a in ((0.13, t), (0.13, u), (0.076, u), (0.076, t))
            ],
            0,
            0.061,
            gold,
        )
    box(0, 0.168, 0, 0.064, 0.336, 0.053, gold)
    box(0, 0.255, 0, 0.102, 0.038, 0.069, rope)
    box(0.053, 0.026, 0, 0.11, 0.052, 0.063, gold)
    box(0.042, 0.108, 0, 0.092, 0.047, 0.063, gold)


def pizza():
    def slice_at(y, w):
        return [
            (-w, y, -0.215),
            (-w * 0.5, y, -0.24),
            (0, y, -0.25),
            (w * 0.5, y, -0.24),
            (w, y, -0.215),
            (0, y, 0.25),
        ]

    loft([slice_at(0, 0.194), slice_at(0.032, 0.197)], rope)
    loft([slice_at(0.032, 0.194), slice_at(0.043, 0.195)], clay)
    loft([slice_at(0.043, 0.18), slice_at(0.05, 0.18)], "ffcf57")
    for p, q in zip(slice_at(0.06, 0.18)[:4], slice_at(0.06, 0.18)[1:]):
        stick(p, q, 0.033, "d9893a")
    for x, z in ((0, 0.087), (0.064, -0.108), (-0.076, -0.121), (-0.026, -0.015)):
        stick((x, 0.047, z), (x, 0.057, z), 0.039, "ba402b")
    for x, z in ((0.044, -0.04), (-0.033, -0.169), (-0.035, 0.051)):
        box(x, 0.056, z, 0.033, 0.011, 0.015, leaf)


def boat():
    def outline(y, scale):
        return [
            (scale * x, y + 0.22 * (x / 2) ** 4, scale * z)
            for x, z in (
                (-2, 0),
                (-1.55, 0.53),
                (-0.76, 0.761),
                (0.82, 0.76),
                (1.63, 0.51),
                (2, 0),
                (1.63, -0.51),
                (0.82, -0.76),
                (-0.76, -0.761),
                (-1.55, -0.53),
            )
        ]

    def strip(a, b, c, d, color):
        for i in range(10):
            loft(
                [[line[i - 1], line[i]] + [back[i], back[i - 1]] for line, back in ((a, b), (c, d))],
                color,
            )

    loft([outline(0, 0.41), outline(0.154, 0.62)], oak)
    for i in range(4):
        y, s = 0.15 + 0.137 * i, 0.62 + 0.095 * i
        strip(
            outline(y, s),
            outline(y, s - 0.045),
            outline(y + 0.137, s + 0.095),
            outline(y + 0.137, s + 0.05),
            [clay, cream, sea, jade][i],
        )
    for x in (-0.9, 0, 0.9):
        box(x, 0.581, 0, 0.289, 0.063, 1.33 - abs(x) * 0.19, wood)
    for s in (-1, 1):
        stick((s * 0.62, 0.704, 0.72), (s * 0.62, 0.802, 0.72), 0.042, gold)
    stick((-0.84, 0.831, 0.24), (1.24, 0.896, -0.213), 0.038, rope)
    stick((-0.84, 0.831, 0.24), (-1.43, 0.842, 0.382), 0.041, wood, 6, 0.12)
    orb((1.32, 0.553, 0), (0.17, 0.18, 0.18), rope)


def parasol():
    stick((0, 0, 0), (0, 2.575, 0), 0.041, cream)
    for i in range(12):
        t, u = tau * i / 12, tau * (i + 1) / 12
        hue = cream if i % 2 else clay

        def p(a, tier):
            r, y = [(0.026, 2.58), (0.722, 2.464), (1.43, 2.01)][tier]
            return Vector((r * sin(a), y, r * cos(a)))

        for j in range(2):
            path = [p(t, j), p(u, j), p(u, j + 1), p(t, j + 1)]
            loft([path, [k - up * 0.025 for k in path]], hue)
        path = [p(t, 2), p(u, 2), p(t, 2).lerp(p(u, 2), 0.5) - up * 0.145]
        loft([path, [k + Vector((0.014 * sin(t), 0, 0.014 * cos(t))) for k in path]], hue)
        stick((0, 1.603, 0), p(t, 1) - up * 0.022, 0.021, wood, 6)
        stick(p(t, 1) - up * 0.022, p(t, 2), 0.02, wood, 6)
    orb((0, 2.58, 0), (0.073, 0.047, 0.073), gold)


def export(build):
    name = build.__name__
    rng.seed("Reunion-" + name)
    vertices.clear()
    faces.clear()
    colors.clear()
    animate = build()
    model = bpy.data.meshes.new(name)
    model.from_pydata(vertices, [], faces)
    model.materials.append(paint)
    if "glow" in colors:
        model.materials.append(light)
    attr = model.color_attributes.new(name="Pigment", type="BYTE_COLOR", domain="CORNER")
    for poly, tone in zip(model.polygons, colors):
        if tone == "glow":
            poly.material_index = 1
            tone = "ffd882"
        rgb = tuple(linear(c / 255) for c in bytes.fromhex(tone))
        for loop in poly.loop_indices:
            attr.data[loop].color = (*rgb, 1)
    bm = bmesh.new()
    bm.from_mesh(model)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bm.to_mesh(model)
    bm.free()
    model.update()
    if model.validate():
        raise ValueError(f"Invalid mesh in {name}")
    obj = bpy.data.objects.new(name, model)
    bpy.context.scene.collection.objects.link(obj)
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    if animate:
        animate(obj)
    bpy.ops.export_scene.gltf(
        filepath=str(OUT / (name + ".glb")),
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_texcoords=False,
        export_animations=bool(animate),
        export_cameras=False,
        export_lights=False,
    )
    print(f"{name}: {len(model.polygons)} triangles, Blender XYZ {obj.dimensions[:]}")
    bpy.data.objects.remove(obj, do_unlink=True)


def generate(recipes):
    targets = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    unknown = set(targets) - {recipe.__name__ for recipe in recipes}
    if unknown:
        raise ValueError(f"Unknown assets: {unknown}")
    for recipe in recipes:
        if not targets or recipe.__name__ in targets:
            export(recipe)


if __name__ == "__main__":
    recipes = (
        arch,
        house,
        villa,
        pier,
        sign,
        crate,
        palm,
        rock,
        stalactite,
        crystal,
        lantern,
        heart,
        key,
        pizza,
        boat,
        parasol,
    )
    generate(recipes)
