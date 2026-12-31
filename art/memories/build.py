"""Wedding album. Run after the cast and coast generators in Blender 5.1.

blender -b --factory-startup --python-exit-code 1 -P art/memories/build.py
"""

import sys
from math import cos, pi, radians, sin, tau
from pathlib import Path
from random import Random

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2] / "assets"
OUT = ROOT / "memories"
CTX = bpy.context
OPS = bpy.ops


def material(name, rgb, metallic=0, glow=0):
    mat = bpy.data.materials.new(name)
    shader = mat.node_tree.nodes["Principled BSDF"]
    shader.inputs["Base Color"].default_value = (*rgb, 1)
    shader.inputs["Metallic"].default_value = metallic
    shader.inputs["Roughness"].default_value = 0.23 if metallic else 0.61
    shader.inputs["Emission Color"].default_value = (*rgb, 1)
    shader.inputs["Emission Strength"].default_value = glow
    return mat


def asset(name, at, size=1, yaw=0, tilt=0, folder="coast"):
    OPS.object.select_all(action="DESELECT")
    OPS.import_scene.gltf(filepath=str(ROOT / folder / (name + ".glb")))
    group = bpy.data.objects.new(name, None)
    CTX.collection.objects.link(group)
    for obj in CTX.selected_objects:
        if not obj.parent:
            obj.parent = group
        if obj.type == "ARMATURE":
            obj.data.pose_position = "REST"
    group.scale = (size,) * 3
    group.location = at
    group.rotation_euler = (radians(tilt), 0, radians(yaw))
    return group


def oval(mat, xyz, size, angle=0, parent=None):
    OPS.mesh.primitive_ico_sphere_add(subdivisions=2, location=xyz)
    obj = CTX.object
    obj.scale = size
    obj.rotation_euler.y = angle
    obj.data.materials.append(mat)
    obj.parent = parent


def band(xyz, radius, thickness, turns, parent=None):
    OPS.mesh.primitive_torus_add(
        major_radius=radius, minor_radius=thickness, location=xyz, rotation=turns
    )
    obj = CTX.object
    obj.data.materials.append(gold)
    obj.parent = parent
    OPS.object.shade_smooth()


def daisies(groom):
    band((0, -0.075, 1.774), 0.24, 0.012, (0, 0, 0), groom)
    for i in range(-4, 5):
        x, y = 0.24 * sin(i * 0.38), -0.08 - 0.24 * cos(i * 0.38)
        z = 1.78 - abs(i) * 0.007
        for j in range(6):
            a = j * tau / 6 + i * 0.4
            oval(
                silk if i % 3 else rose,
                (x + 0.032 * sin(a), y, z + 0.032 * cos(a)),
                (0.022, 0.016, 0.035),
                a,
                groom,
            )
        oval(gold, (x, y - 0.017, z), (0.023,) * 3, parent=groom)


def aim(obj, target):
    obj.rotation_euler = (Vector(target) - obj.location).to_track_quat("-Z", "Y").to_euler()


def setup(scene, width, elevation, height, focus, sky=(0.89, 0.365, 0.19)):
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 16
    scene.cycles.use_denoising = True
    scene.render.resolution_x = 512
    scene.render.resolution_y = 400
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "JPEG"
    scene.render.image_settings.quality = 96
    scene.world = bpy.data.worlds.new("Dusk")
    scene.world.node_tree.nodes["Background"].inputs[0].default_value = (0.15, 0.115, 0.1, 1)
    OPS.mesh.primitive_plane_add(size=30, location=(0, 7, 4), rotation=(pi / 2, 0, 0))
    CTX.object.data.materials.append(material("Evening", sky, glow=0.85))
    scene.view_settings.look = "AgX - Medium High Contrast"
    for pos, power, color in [
        ((-3, -2, 4), 320, (1, 0.78, 0.56)),
        ((2, -3, 2.4), 170, (1, 0.88, 0.78)),
        ((0, 2, 4), 850, (1, 0.56, 0.22)),
    ]:
        OPS.object.light_add(type="AREA", location=pos)
        lamp = CTX.object
        aim(lamp, (0, 0, 1.25))
        lamp.data.energy = power
        lamp.data.shape = "DISK"
        lamp.data.size = 2.6
        lamp.data.color = color
    OPS.object.camera_add(location=(0, -5, elevation))
    cam = CTX.object
    scene.camera = cam
    aim(cam, (0, -0.2, height))
    cam.data.lens = 36 * 4.8 / width
    cam.data.dof.use_dof = True
    cam.data.dof.focus_distance = (Vector((0, focus, height)) - cam.location).length
    cam.data.dof.aperture_fstop = 1.8


def vows():
    setup(CTX.scene, 3.04, 1.36, 1.07, -0.34)
    daisies(asset("friend", (-0.39, 0, 0), 1, 24, folder="cast"))
    asset("zarzour", (0.44, -0.16, 0), 1, -8, folder="cast")
    asset("arch", (0, 1, -0.02), 0.53)
    asset("heart", (0, 0.65, 1.93), 0.48)
    for s in (-1, 1):
        asset("palm", (1.1 * s, 4, 0), 0.65, 90 * s)
        asset("lantern", (1.05 * s, 0.1, 0.19), 0.95)
        oval(gold, (1.05 * s, 0.1, -0.02), (0.23, 0.23, 0.23))
    for j in range(-12, 13):
        oval(light, (0.12 * j, 0.69, 2.31 - 0.29 * sin(j * 0.25) ** 2), (0.023,) * 3)


def rings():
    setup(CTX.scene, 2.08, 1.62, 1.31, -0.56, (0.019, 0.108, 0.145))
    daisies(asset("friend", (0.46, 0, 0), 1, -31, 6, "cast"))
    asset("zarzour", (-0.41, -0.37, 0), 1, 12, 1, "cast")
    for i in (-1, 1):
        asset("palm", (1.84 * i, 3.8, -1.46), 0.86)
    for j in range(-13, 14):
        oval(light, (0.144 * j, 1.95, 1.82 + 0.002 * j * j), (0.028,) * 3)
        oval(light, (0.144 * j, 1.95, 2.25 - 0.002 * j * j), (0.021,) * 3)
    for i in (-1, 1):
        asset("lantern", (i * 0.67, -1.05, 0.46), 0.79)
    oval(rose, (0, -1.07, 0.62), (0.64, 0.5, 0.21))
    oval(gold, (0, -1.07, 0.59), (0.66, 0.51, 0.15))
    band((-0.087, -1.035, 0.938), 0.147, 0.022, (1.15, 0, -0.4))
    band((0.087, -1.105, 0.938), 0.147, 0.022, (1.83, 0, -0.4))
    oval(silk, (0.072, -1.14, 1.087), (0.043,) * 3)


def kiss():
    setup(CTX.scene, 1.53, 1.65, 1.57, -0.21)
    # A cheek kiss leaves Zarzour's expression visible in the close-up.
    friend = asset("friend", (0, 0, 0), 1, 73, -5, "cast")
    cheek = Vector((0.176, -0.187, 1.58))
    lips = Vector((0, -0.551, 1.373))
    friend.location = cheek - friend.rotation_euler.to_matrix() @ lips
    daisies(friend)
    asset("zarzour", (0.289, -0.08, 0), 1, -4, folder="cast")
    asset("heart", (0.105, 1, 2.02), 0.32)
    for i in (-1, 1):
        asset("palm", (i * 1.89, 3, -1.5), 0.86, 90 * i)
    oval(light, (0, 4.6, 0.56), (1.54,) * 3)
    rng = Random(95)
    for _ in range(55):
        oval(
            rng.choice([silk, rose, gold]),
            (rng.uniform(-1.7, 1.7), rng.uniform(0.8, 2.5), rng.uniform(0.3, 2.6)),
            (0.016, 0.009, 0.039),
            rng.uniform(-pi, pi),
        )


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    for pose in (vows, rings, kiss):
        if "--" in sys.argv and pose.__name__ not in sys.argv[sys.argv.index("--") + 1 :]:
            continue
        OPS.wm.read_factory_settings(use_empty=True)
        silk = material("Ivory", (1, 0.87, 0.62))
        gold = material("Gold", (0.97, 0.57, 0.13), 0.78)
        rose = material("Rose", (0.58, 0.045, 0.062))
        light = material("Sun", (1, 0.48, 0.11), glow=6)
        OPS.mesh.primitive_plane_add(size=150)
        CTX.object.data.materials.append(material("Marble", (0.43, 0.28, 0.165)))
        pose()
        CTX.scene.render.filepath = str(OUT / (pose.__name__ + ".jpg"))
        OPS.render.render(write_still=True)
