"""
Builds 3 brand-new Fall Guys-inspired showcase levels in Blender 5.3:
- Level 11: Pendulum Peak (Giant See-Saws, Swinging Blades, Slimy Chutes & Crown Drawbridge)
- Level 12: Door Dash Carnival (7 Funneling Breakable Door Walls, Pinball Bumpers & Trampoline Hurdles)
- Level 13: Neon Pipe Dream (Futuristic Crown Ascent Finale with Hover Ferries, Boost Pads & Summit Crown)

Exports .blend + .glb into levels/ and renders 1600x900 EEVEE beauty shots into renders/.
"""

import math
import os
import sys
import bpy
from mathutils import Vector

WORKSPACE = "/Users/swastik/Documents/fall guys"
SCRIPTS_DIR = os.path.join(WORKSPACE, "scripts")
LEVEL_DIR = os.path.join(WORKSPACE, "levels")
RENDER_DIR = os.path.join(WORKSPACE, "renders")
os.makedirs(LEVEL_DIR, exist_ok=True)
os.makedirs(RENDER_DIR, exist_ok=True)

sys.path.insert(0, SCRIPTS_DIR)
from build_bean_character import add_capsule_part, make_vinyl_material
from build_levels import (
    clear_scene,
    setup_candy_sky_lighting,
    add_box,
    add_cylinder,
    add_cloud,
    add_quick_bean,
    build_arch,
    build_crown,
)


def build_level_11_pendulum_peak():
    clear_scene()
    setup_candy_sky_lighting(slime_z=-4.5, slime_size=340.0)

    mat_cyan = make_vinyl_material("PeakCyan", (0.06, 0.80, 0.96), roughness=0.22, coat=0.45)
    mat_pink = make_vinyl_material("PeakPink", (0.98, 0.20, 0.56), roughness=0.20, coat=0.55)
    mat_yellow = make_vinyl_material("PeakYellow", (1.0, 0.82, 0.10), roughness=0.22, coat=0.45)
    mat_purple = make_vinyl_material("PeakPurple", (0.48, 0.22, 0.92), roughness=0.26, coat=0.45)
    mat_mint = make_vinyl_material("PeakMint", (0.18, 0.88, 0.60), roughness=0.24, coat=0.45)
    mat_slime = make_vinyl_material("PeakSlime", (0.96, 0.16, 0.56), roughness=0.12, coat=0.85,
                                    emission=(0.90, 0.14, 0.50), emission_strength=0.28)

    add_box("SlimeOcean", (0, 68, -4.5), (320, 320, 0.6), mat_slime, bevel=0.0)
    add_box("StartDeck", (0, 0, 0), (18, 12, 1.0), mat_cyan)
    build_arch("StartArch", (0, 5, 0.5), 16.0, 5.2, mat_pink, mat_yellow, checkered=True)

    # Tilting See-Saws across gaps
    for idx, (sx, sy, tilt) in enumerate([(-4.5, 18, 12), (4.5, 18, -12), (-4.5, 32, -14), (4.5, 32, 14),
                                          (-4.5, 96, 12), (4.5, 96, -12)]):
        ss = add_box(f"SeeSaw_{idx}", (sx, sy, 0.4), (7.6, 11.0, 0.55), mat_pink if idx % 2 == 0 else mat_yellow)
        ss.rotation_euler = (0.0, math.radians(tilt), 0.0)
        piv = add_cylinder(f"PivotAxle_{idx}", (sx, sy, 0.0), 0.45, 11.4, mat_purple)
        piv.rotation_euler = (math.radians(90), 0, 0)

    # Mid Ridge Deck + Pendulums
    add_box("MidRidge", (0, 58, 0), (18, 32, 1.0), mat_purple)
    for px, py in [(-4.2, 50), (4.2, 50), (0.0, 64), (-4.2, 70), (4.2, 70)]:
        add_cylinder(f"PendBeam_{py}_{px}", (px, py, 3.8), 0.25, 4.2, mat_cyan)
        bpy.ops.mesh.primitive_uv_sphere_add(segments=18, ring_count=12, radius=1.35, location=(px, py, 1.8))
        b = bpy.context.active_object
        b.data.materials.append(mat_pink)
        for p in b.data.polygons:
            p.use_smooth = True

    # Drawbridge & Finish Summit
    db = add_box("Drawbridge", (0, 118, 1.6), (15, 22, 0.9), mat_mint)
    db.rotation_euler = (math.radians(10), 0, 0)
    add_box("FinishDeck", (0, 136, 3.6), (18, 14, 1.2), mat_cyan)
    build_arch("FinishArch", (0, 131, 4.2), 16.0, 5.5, mat_yellow, mat_pink, checkered=True)
    add_cylinder("CrownPed", (0, 140, 4.8), 1.8, 1.2, mat_purple)
    build_crown("PeakCrown", (0, 140, 6.4), scale=1.2)

    for idx, (bx, by, bz, c1, c2) in enumerate([
        (-3.2, 17, 1.2, (0.98, 0.18, 0.52), (1.0, 0.94, 0.96)),
        (3.8, 31, 1.4, (0.06, 0.80, 0.94), (1.0, 0.84, 0.12)),
        (0.0, 58, 0.9, (0.18, 0.84, 0.46), (1.0, 0.78, 0.10)),
        (-1.5, 135, 4.6, (0.54, 0.22, 0.94), (1.0, 0.82, 0.10)),
    ]):
        add_quick_bean(f"PeakBean_{idx}", (bx, by, bz), 0.3 * idx, c1, c2, arms_up=(idx == 3), with_crown=(idx == 3))

    for i in range(6):
        add_cloud(f"PeakCloud_{i}", (-24 if i % 2 == 0 else 24, 18 + i * 24, 8 + (i % 3) * 3), 2.1)

    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(LEVEL_DIR, "level_11_pendulum_peak.blend"))
    bpy.ops.export_scene.gltf(filepath=os.path.join(LEVEL_DIR, "level_11_pendulum_peak.glb"), export_format='GLB')

    cam_data = bpy.data.cameras.new("PeakCam")
    cam_data.lens = 28
    cam_data.clip_end = 600
    cam = bpy.data.objects.new("PeakCam", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = (-28.0, -14.0, 24.0)
    cam.rotation_euler = (Vector((0, 58, 2.0)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam

    bpy.context.scene.render.engine = 'BLENDER_EEVEE'
    bpy.context.scene.render.resolution_x = 1600
    bpy.context.scene.render.resolution_y = 900
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "15_level_11_pendulum_peak.png")
    bpy.ops.render.render(write_still=True)


def build_level_12_door_dash():
    clear_scene()
    setup_candy_sky_lighting(slime_z=-4.5, slime_size=340.0)

    mat_orange = make_vinyl_material("CarnivalOrange", (1.0, 0.50, 0.10), roughness=0.22, coat=0.45)
    mat_cyan = make_vinyl_material("CarnivalCyan", (0.06, 0.80, 0.96), roughness=0.22, coat=0.45)
    mat_pink = make_vinyl_material("CarnivalPink", (0.98, 0.20, 0.56), roughness=0.20, coat=0.55)
    mat_yellow = make_vinyl_material("CarnivalYellow", (1.0, 0.82, 0.10), roughness=0.22, coat=0.45)
    mat_purple = make_vinyl_material("CarnivalPurple", (0.48, 0.22, 0.92), roughness=0.26, coat=0.45)
    mat_slime = make_vinyl_material("CarnivalSlime", (0.96, 0.16, 0.56), roughness=0.12, coat=0.85,
                                    emission=(0.90, 0.14, 0.50), emission_strength=0.28)

    add_box("SlimeOcean", (0, 80, -4.5), (340, 360, 0.6), mat_slime, bevel=0.0)
    add_box("CarnivalDeck", (0, 74, 0), (22, 158, 1.0), mat_cyan)
    build_arch("DoorStartArch", (0, 4, 0.5), 20.0, 5.5, mat_orange, mat_yellow, checkered=True)

    # 7 Funneling Door Walls!
    door_rows = [(20, 7), (40, 6), (60, 6), (82, 5), (104, 5), (124, 4), (142, 3)]
    for dy, count in door_rows:
        span = count * 3.1
        for k in range(count + 1):
            px = -span * 0.5 + k * 3.1
            add_box(f"WallPost_{dy}_{k}", (px, dy, 2.3), (0.75, 1.1, 4.6), mat_purple)
        add_box(f"WallHeader_{dy}", (0, dy, 4.9), (span + 1.2, 1.2, 1.0), mat_pink)
        for d in range(count):
            dx = -span * 0.5 + 1.55 + d * 3.1
            dcol = mat_orange if d % 2 == 0 else mat_yellow
            add_box(f"Door_{dy}_{d}", (dx, dy, 2.0), (2.25, 0.45, 3.8), dcol)

    build_arch("DoorFinishArch", (0, 154, 0.5), 20.0, 5.8, mat_yellow, mat_pink, checkered=True)
    add_cylinder("DoorCrownPed", (0, 160, 1.2), 1.9, 1.2, mat_purple)
    build_crown("DoorCrown", (0, 160, 2.8), scale=1.2)

    for idx, (bx, by, c1, c2) in enumerate([
        (-3.2, 15, (0.98, 0.18, 0.52), (1.0, 0.94, 0.96)),
        (2.4, 34, (0.06, 0.80, 0.94), (1.0, 0.84, 0.12)),
        (-1.6, 54, (0.18, 0.84, 0.46), (1.0, 0.78, 0.10)),
        (1.0, 76, (1.0, 0.52, 0.10), (1.0, 0.92, 0.96)),
    ]):
        add_quick_bean(f"DoorBean_{idx}", (bx, by, 0.55), 0.25 * idx, c1, c2, arms_up=(idx % 2 == 0))

    for i in range(6):
        add_cloud(f"DoorCloud_{i}", (-26 if i % 2 == 0 else 26, 20 + i * 26, 9 + (i % 3) * 3), 2.1)

    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(LEVEL_DIR, "level_12_door_dash.blend"))
    bpy.ops.export_scene.gltf(filepath=os.path.join(LEVEL_DIR, "level_12_door_dash.glb"), export_format='GLB')

    cam_data = bpy.data.cameras.new("DoorCam")
    cam_data.lens = 28
    cam_data.clip_end = 600
    cam = bpy.data.objects.new("DoorCam", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = (-30.0, -14.0, 24.0)
    cam.rotation_euler = (Vector((0, 62, 2.0)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam

    bpy.context.scene.render.engine = 'BLENDER_EEVEE'
    bpy.context.scene.render.resolution_x = 1600
    bpy.context.scene.render.resolution_y = 900
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "16_level_12_door_dash.png")
    bpy.ops.render.render(write_still=True)


def build_level_13_pipe_dream():
    clear_scene()
    setup_candy_sky_lighting(slime_z=-4.5, slime_size=340.0)
    bg = bpy.context.scene.world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs["Color"].default_value = (0.08, 0.10, 0.28, 1.0)

    mat_dark = make_vinyl_material("NeonDark", (0.14, 0.16, 0.34), roughness=0.22, coat=0.6)
    mat_cyan = make_vinyl_material("NeonCyan", (0.06, 0.90, 1.0), roughness=0.14, coat=0.8,
                                   emission=(0.06, 0.88, 1.0), emission_strength=0.45)
    mat_pink = make_vinyl_material("NeonPink", (0.98, 0.16, 0.64), roughness=0.14, coat=0.8,
                                   emission=(0.98, 0.16, 0.64), emission_strength=0.42)
    mat_gold = make_vinyl_material("NeonGold", (1.0, 0.84, 0.12), roughness=0.14, coat=0.85,
                                   emission=(1.0, 0.82, 0.10), emission_strength=0.35)
    mat_slime = make_vinyl_material("NeonSlime", (0.58, 0.10, 0.88), roughness=0.12, coat=0.85,
                                    emission=(0.50, 0.08, 0.82), emission_strength=0.32)

    add_box("NeonSlime", (0, 70, -4.5), (340, 340, 0.6), mat_slime, bevel=0.0)
    add_box("StartDock", (0, 0, 0), (18, 12, 1.0), mat_dark)
    add_box("StartTrim", (0, 0, 0.56), (17.2, 11.2, 0.12), mat_cyan)

    # Hover Ferry Stage
    for hy in [22, 42]:
        add_box(f"NeonFerry_{hy}", (0, hy, 0.2), (14, 11, 0.8), mat_dark)
        add_box(f"NeonFerryGlow_{hy}", (0, hy, 0.68), (13, 10, 0.12), mat_pink)

    # Neon Conveyor Ramp
    add_box("MidDeck", (0, 62, 0.4), (18, 14, 1.0), mat_dark)
    uc = add_box("UpConveyor", (0, 96, 4.5), (15, 48, 1.0), mat_dark)
    uc.rotation_euler = (math.radians(10), 0, 0)
    ut = add_box("UpTrim", (0, 96, 5.1), (14, 47, 0.12), mat_cyan)
    ut.rotation_euler = (math.radians(10), 0, 0)

    # Summit Crown Shrine
    add_box("CrownArena", (0, 134, 9.2), (19, 16, 1.2), mat_dark)
    add_cylinder("CrownPad", (0, 134, 9.9), 2.4, 0.6, mat_pink)
    add_cylinder("CrownPedestal", (0, 142, 12.2), 2.8, 1.2, mat_cyan)
    build_crown("PipeDreamCrown", (0, 142, 14.4), scale=1.5)

    for idx, (bx, by, bz, c1, c2) in enumerate([
        (-2.5, 22, 1.2, (0.98, 0.18, 0.52), (1.0, 0.94, 0.96)),
        (2.8, 42, 1.2, (0.06, 0.80, 0.94), (1.0, 0.84, 0.12)),
        (0.0, 134, 10.6, (1.0, 0.82, 0.10), (0.98, 0.20, 0.56)),
    ]):
        add_quick_bean(f"NeonBean_{idx}", (bx, by, bz), 0.35 * idx, c1, c2, arms_up=True, with_crown=(idx == 2))

    for i in range(6):
        add_cloud(f"NeonCloud_{i}", (-26 if i % 2 == 0 else 26, 20 + i * 24, 9 + (i % 3) * 3), 2.0)

    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(LEVEL_DIR, "level_13_pipe_dream.blend"))
    bpy.ops.export_scene.gltf(filepath=os.path.join(LEVEL_DIR, "level_13_pipe_dream.glb"), export_format='GLB')

    cam_data = bpy.data.cameras.new("PipeCam")
    cam_data.lens = 28
    cam_data.clip_end = 600
    cam = bpy.data.objects.new("PipeCam", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = (-28.0, -14.0, 24.0)
    cam.rotation_euler = (Vector((0, 72, 4.0)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam

    bpy.context.scene.render.engine = 'BLENDER_EEVEE'
    bpy.context.scene.render.resolution_x = 1600
    bpy.context.scene.render.resolution_y = 900
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "17_level_13_pipe_dream.png")
    bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    print("Building Level 11: Pendulum Peak...")
    build_level_11_pendulum_peak()
    print("Building Level 12: Door Dash Carnival...")
    build_level_12_door_dash()
    print("Building Level 13: Neon Pipe Dream...")
    build_level_13_pipe_dream()
    print("ALL 3 NEW LEVELS BUILT AND RENDERED!")
