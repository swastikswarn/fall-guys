"""
Builds 3 additional Fall Guys-inspired 3D levels:
- Level 04: Slime Ascent (Vertical Climb Race)
- Level 05: Fall Ball Stadium (Team Soccer Arena)
- Level 06: Fruit Memory Grid (Logic / Memory Round)

Exports .blend and .glb files and renders EEVEE beauty shots.
"""

import math
import os
import sys
import bpy
import bmesh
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


def build_level_04_slime_climb():
    clear_scene()
    setup_candy_sky_lighting(slime_z=-0.6, slime_size=260.0)

    mat_cyan = make_vinyl_material("Mat_Cyan", (0.08, 0.80, 0.94), roughness=0.28, coat=0.5)
    mat_pink = make_vinyl_material("Mat_Pink", (0.98, 0.20, 0.56), roughness=0.28, coat=0.5)
    mat_yellow = make_vinyl_material("Mat_Yellow", (1.0, 0.82, 0.10), roughness=0.28, coat=0.5)
    mat_purple = make_vinyl_material("Mat_Purple", (0.50, 0.22, 0.92), roughness=0.30, coat=0.45)
    mat_orange = make_vinyl_material("Mat_Orange", (1.0, 0.46, 0.10), roughness=0.28, coat=0.5)
    mat_mint = make_vinyl_material("Mat_Mint", (0.20, 0.88, 0.62), roughness=0.30, coat=0.45)
    mat_white = make_vinyl_material("Mat_White", (0.96, 0.97, 0.99), roughness=0.25, coat=0.5)
    mat_dark = make_vinyl_material("Mat_Dark", (0.14, 0.16, 0.24), roughness=0.30, coat=0.4)

    # Tier 0: Start Deck + Bounce Pad
    add_box("Climb_Start", (0, 0, 0.2), (12, 8, 1.2), mat_cyan, bevel=0.14)
    for ix in range(8):
        m = mat_white if ix % 2 == 0 else mat_dark
        add_box(f"Climb_StartChk_{ix}", (-4.2 + ix * 1.2, 2.8, 0.84), (1.1, 1.0, 0.08), m, bevel=0.01)
    add_cylinder("Climb_Bounce1", (3.8, 5.2, 1.15), 1.6, 0.6, mat_yellow, bevel=0.06)
    add_cylinder("Climb_BounceBase1", (3.8, 5.2, 0.75), 1.75, 0.6, mat_purple, bevel=0.06)

    # Tier 1: Zig-zag Ramp + Pusher Wall (going +X, z = 1.4 .. 3.8)
    add_box("Climb_Ramp1", (4.5, 9.5, 2.2), (14, 5.5, 0.9), mat_mint, rot=(0, math.radians(-12), 0), bevel=0.12)
    # Pusher Wall along back of Tier 1
    add_box("Pusher_Wall", (6.5, 12.6, 5.2), (14, 1.4, 4.4), mat_purple, bevel=0.12)
    for idx, (px, ext) in enumerate([(1.5, 1.8), (6.0, 3.0), (10.5, 1.4)]):
        add_box(f"Pusher_Block_{idx}", (px, 11.8 - ext * 0.5, 4.3), (2.4, ext, 1.8), mat_pink, bevel=0.10)
        add_box(f"Pusher_Band_{idx}", (px, 11.8 - ext, 4.3), (2.2, 0.12, 0.45), mat_yellow, bevel=0.02)

    # Tier 2: Turn Platform + Conveyor Ball Slope (going -X, z = 4.2 .. 7.8)
    add_box("Climb_Landing1", (13.0, 14.5, 3.8), (6.5, 9.5, 1.0), mat_cyan, bevel=0.14)
    add_box("Climb_Slope2", (3.5, 18.0, 5.8), (15.0, 6.4, 0.9), mat_orange, rot=(0, math.radians(-14), 0), bevel=0.12)
    for s in range(5):
        sx = -2.5 + s * 3.0
        sz = 7.45 - s * 0.72
        add_box(f"Conveyor_Chevron_{s}", (sx, 18.0, sz), (0.6, 4.4, 0.1), mat_white, rot=(0, math.radians(-14), 0), bevel=0.02)

    # Rolling Giant Fruit / Boulders on Slope 2
    for b_idx, (bx, by, bz, bcol) in enumerate([(0.5, 16.5, 7.6, mat_pink), (5.8, 19.3, 6.2, mat_yellow), (-1.8, 19.0, 8.2, mat_purple)]):
        bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=16, radius=1.05, location=(bx, by, bz))
        ball = bpy.context.active_object
        ball.name = f"Boulder_{b_idx}"
        ball.data.materials.append(bcol)
        for p in ball.data.polygons:
            p.use_smooth = True

    # Tier 3: Top Landing + Narrow Balance Beams + Swinging Hammers (going +X, z = 8.0 .. 10.6)
    add_box("Climb_Landing2", (-5.5, 22.0, 7.5), (6.5, 9.0, 1.0), mat_purple, bevel=0.14)
    for b_idx, by in enumerate([24.2, 27.6]):
        add_box(f"Balance_Beam_{b_idx}", (2.5, by, 8.2), (14.5, 1.15, 0.65), mat_yellow, bevel=0.08)

    # Overhead Swinging Hammers on Balance Beams
    for h_idx, (hx, tilt) in enumerate([(0.0, 24), (5.5, -26)]):
        add_cylinder(f"ClimbHam_L_{h_idx}", (hx, 22.5, 10.8), 0.3, 5.6, mat_purple, bevel=0.04)
        add_cylinder(f"ClimbHam_R_{h_idx}", (hx, 29.3, 10.8), 0.3, 5.6, mat_purple, bevel=0.04)
        add_box(f"ClimbHam_Beam_{h_idx}", (hx, 25.9, 13.6), (0.6, 7.4, 0.6), mat_cyan, bevel=0.06)
        ang = math.radians(tilt)
        alen = 3.6
        add_cylinder(f"ClimbHam_Shaft_{h_idx}", (hx, 25.9 + math.sin(ang) * 1.8, 13.4 - math.cos(ang) * 1.8),
                     0.20, alen, mat_white, rot=(ang, 0, 0), bevel=0.03)
        add_cylinder(f"ClimbHam_Head_{h_idx}", (hx, 25.9 + math.sin(ang) * alen, 13.4 - math.cos(ang) * alen),
                     0.72, 1.9, mat_pink, rot=(0, math.radians(90), 0), bevel=0.07)

    # Tier 4: Finish Deck & Crown
    add_box("Climb_FinishDeck", (13.0, 26.0, 8.6), (8.5, 9.5, 1.2), mat_cyan, bevel=0.14)
    build_arch("Climb_FinishArch", (11.2, 26.0, 9.2), 7.6, 4.6, mat_yellow, mat_pink, checkered=True, mat_white=mat_white, mat_dark=mat_dark)
    # Rotate finish arch to face -X approach
    bpy.data.objects["Climb_FinishArch"].rotation_euler = (0, 0, math.radians(90))
    add_cylinder("Climb_CrownPed", (15.0, 26.0, 9.6), 1.4, 0.8, mat_purple, bevel=0.08)
    build_crown("Climb_Crown", (15.0, 26.0, 11.0), scale=0.95)

    # Clouds & Climbing Beans
    for idx, cl in enumerate([((-10, 6, 6), 1.7), ((18, 8, 9), 1.9), ((-12, 24, 12), 2.0), ((20, 28, 13), 2.1), ((4, 36, 10), 1.8)]):
        add_cloud(f"ClimbCloud_{idx}", cl[0], cl[1])

    climbers = [
        ("CBean_1", (1.2, 8.8, 1.95), -1.3, (0.98, 0.16, 0.50), (1.0, 0.94, 0.96), True, False),
        ("CBean_2", (8.5, 10.6, 3.35), -1.5, (0.18, 0.84, 0.46), (1.0, 0.78, 0.10), False, False),
        ("CBean_3", (3.5, 18.0, 6.28), 1.6, (0.06, 0.80, 0.94), (1.0, 0.90, 0.12), True, False),
        ("CBean_4", (2.5, 24.2, 8.55), -1.5, (1.00, 0.78, 0.08), (0.98, 0.20, 0.50), False, False),
        ("CBean_5", (13.6, 26.0, 9.22), 1.5, (0.55, 0.22, 0.96), (1.0, 0.80, 0.10), True, True),
    ]
    for bn, bl, br, bc, bnd, up, cr in climbers:
        add_quick_bean(bn, bl, br, bc, bnd, arms_up=up, with_crown=cr)

    blend_path = os.path.join(LEVEL_DIR, "level_04_slime_climb.blend")
    glb_path = os.path.join(LEVEL_DIR, "level_04_slime_climb.glb")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    bpy.ops.export_scene.gltf(filepath=glb_path, export_format='GLB')

    cam_data = bpy.data.cameras.new("ClimbCam")
    cam_data.lens = 30
    cam_data.clip_end = 500
    cam = bpy.data.objects.new("ClimbCam", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = (-18.0, -14.0, 22.5)
    cam.rotation_euler = (Vector((4.5, 15.0, 5.5)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam

    bpy.context.scene.render.engine = 'BLENDER_EEVEE'
    bpy.context.scene.render.resolution_x = 1600
    bpy.context.scene.render.resolution_y = 900
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "08_level_04_slime_climb.png")
    bpy.ops.render.render(write_still=True)


def build_level_05_team_soccer():
    clear_scene()
    setup_candy_sky_lighting(slime_z=-3.5, slime_size=260.0)

    mat_pink_pitch = make_vinyl_material("Mat_PinkPitch", (0.96, 0.34, 0.64), roughness=0.34, coat=0.35)
    mat_cyan_pitch = make_vinyl_material("Mat_CyanPitch", (0.14, 0.78, 0.92), roughness=0.34, coat=0.35)
    mat_pink = make_vinyl_material("Mat_Pink", (0.98, 0.16, 0.52), roughness=0.26, coat=0.5)
    mat_cyan = make_vinyl_material("Mat_Cyan", (0.04, 0.74, 0.94), roughness=0.26, coat=0.5)
    mat_yellow = make_vinyl_material("Mat_Yellow", (1.0, 0.82, 0.10), roughness=0.26, coat=0.5)
    mat_purple = make_vinyl_material("Mat_Purple", (0.48, 0.22, 0.90), roughness=0.30, coat=0.45)
    mat_white = make_vinyl_material("Mat_White", (0.97, 0.98, 1.0), roughness=0.22, coat=0.55)
    mat_gold = make_vinyl_material("Mat_Gold", (1.0, 0.78, 0.10), roughness=0.18, coat=0.7)

    # Split Pitch (Pink Team Left -X, Cyan Team Right +X)
    add_box("Pitch_Pink", (-8.5, 0, -0.5), (17.0, 22.0, 1.0), mat_pink_pitch, bevel=0.12)
    add_box("Pitch_Cyan", (8.5, 0, -0.5), (17.0, 22.0, 1.0), mat_cyan_pitch, bevel=0.12)
    add_box("Pitch_CenterLine", (0, 0, 0.03), (0.45, 21.6, 0.06), mat_white, bevel=0.01)

    bpy.ops.mesh.primitive_torus_add(major_radius=3.5, minor_radius=0.18, location=(0, 0, 0.04))
    circ = bpy.context.active_object
    circ.scale = (1.0, 1.0, 0.25)
    circ.data.materials.append(mat_white)

    # Perimeter Inflatable Walls
    add_box("Wall_North", (0, 11.4, 1.2), (35.0, 1.0, 2.4), mat_purple, bevel=0.16)
    add_box("Wall_South", (0, -11.4, 1.2), (35.0, 1.0, 2.4), mat_purple, bevel=0.16)
    for sx, m in [(-17.4, mat_pink), (17.4, mat_cyan)]:
        add_box(f"Wall_EndTop_{sx}", (sx, 0, 1.2), (1.0, 7.5, 2.4), m, bevel=0.14)
        bpy.data.objects[f"Wall_EndTop_{sx}"].location.y = 7.4
        add_box(f"Wall_EndBot_{sx}", (sx, -7.4, 1.2), (1.0, 7.5, 2.4), m, bevel=0.14)

    # Left (Pink) & Right (Cyan) Giant Goal Arches + Goal Nets/Zones
    for side_x, gm, label in [(-17.8, mat_pink, "Pink"), (17.8, mat_cyan, "Cyan")]:
        add_box(f"GoalFloor_{label}", (side_x + (1.8 if side_x > 0 else -1.8), 0, -0.45), (3.8, 8.0, 0.9), gm, bevel=0.1)
        arch = build_arch(f"GoalArch_{label}", (side_x, 0, 0), 7.6, 4.6, gm, mat_yellow)
        arch.rotation_euler = (0, 0, math.radians(90))

    # Central Overhead Rotating Cross Spinners (iconic Fall Ball obstacle)
    for sy in (-4.8, 4.8):
        add_cylinder(f"SpinnerHub_{sy}", (0, sy, 3.2), 0.75, 2.8, mat_purple, bevel=0.08)
        add_box(f"SpinnerBarA_{sy}", (0, sy, 2.1), (6.5, 0.55, 0.55), mat_yellow, rot=(0, 0, math.radians(25)), bevel=0.08)
        add_box(f"SpinnerBarB_{sy}", (0, sy, 2.1), (0.55, 6.5, 0.55), mat_yellow, rot=(0, 0, math.radians(25)), bevel=0.08)

    # 2 Giant Soccer Balls
    for b_idx, (bx, by) in enumerate([(-2.8, -1.8), (3.4, 2.2)]):
        bpy.ops.mesh.primitive_uv_sphere_add(segments=28, ring_count=18, radius=1.65, location=(bx, by, 1.65))
        ball = bpy.context.active_object
        ball.name = f"FallBall_{b_idx}"
        ball.data.materials.append(mat_white)
        for p in ball.data.polygons:
            p.use_smooth = True
        bpy.ops.mesh.primitive_torus_add(major_radius=1.64, minor_radius=0.14, location=(bx, by, 1.65),
                                          rotation=(math.radians(35 + b_idx * 40), math.radians(25), 0))
        band = bpy.context.active_object
        band.data.materials.append(mat_gold)
        for p in band.data.polygons:
            p.use_smooth = True

    # Pink Team vs Cyan Team Beans!
    players = [
        ("PinkP1", (-6.2, -2.5, 0.02), -1.2, (0.98, 0.16, 0.52), (1.0, 0.94, 0.96), True),
        ("PinkP2", (-9.5, 3.2, 0.02), -1.6, (0.98, 0.16, 0.52), (1.0, 0.85, 0.20), False),
        ("PinkGK", (-14.8, 0.2, 0.02), -1.5, (0.98, 0.16, 0.52), (1.0, 0.94, 0.96), True),
        ("CyanP1", (6.2, 2.6, 0.02), 1.8, (0.04, 0.78, 0.94), (1.0, 0.94, 0.96), True),
        ("CyanP2", (9.8, -3.5, 0.02), 1.4, (0.04, 0.78, 0.94), (1.0, 0.85, 0.20), False),
        ("CyanGK", (14.8, -0.4, 0.02), 1.5, (0.04, 0.78, 0.94), (1.0, 0.94, 0.96), True),
    ]
    for pn, pl, pr, bc, bnd, up in players:
        add_quick_bean(pn, pl, pr, bc, bnd, arms_up=up)

    # Clouds
    for idx, cl in enumerate([((-22, 16, 6), 1.9), ((22, 16, 7), 1.8), ((0, 22, 9), 2.1), ((-20, -16, 5), 1.6), ((20, -16, 6), 1.7)]):
        add_cloud(f"BallCloud_{idx}", cl[0], cl[1])

    blend_path = os.path.join(LEVEL_DIR, "level_05_team_soccer.blend")
    glb_path = os.path.join(LEVEL_DIR, "level_05_team_soccer.glb")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    bpy.ops.export_scene.gltf(filepath=glb_path, export_format='GLB')

    cam_data = bpy.data.cameras.new("BallCam")
    cam_data.lens = 30
    cam_data.clip_end = 500
    cam = bpy.data.objects.new("BallCam", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = (-2.0, -32.0, 22.0)
    cam.rotation_euler = (Vector((0, 0, 1.0)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam

    bpy.context.scene.render.engine = 'BLENDER_EEVEE'
    bpy.context.scene.render.resolution_x = 1600
    bpy.context.scene.render.resolution_y = 900
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "09_level_05_team_soccer.png")
    bpy.ops.render.render(write_still=True)


def add_fruit_icon(name, loc, fruit_type, scale=1.0):
    mat_cherry = make_vinyl_material(f"{name}_Cherry", (0.96, 0.14, 0.30), roughness=0.20, coat=0.65)
    mat_stem = make_vinyl_material(f"{name}_Stem", (0.20, 0.80, 0.34), roughness=0.30, coat=0.4)
    mat_orange = make_vinyl_material(f"{name}_Orange", (1.0, 0.50, 0.08), roughness=0.24, coat=0.55)
    mat_banana = make_vinyl_material(f"{name}_Banana", (1.0, 0.86, 0.12), roughness=0.24, coat=0.55)
    mat_melon = make_vinyl_material(f"{name}_Melon", (0.98, 0.26, 0.48), roughness=0.25, coat=0.5)

    root = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(root)
    root.location = loc
    root.scale = (scale, scale, scale)

    if fruit_type == "cherry":
        for sx in (-0.36, 0.36):
            bpy.ops.mesh.primitive_uv_sphere_add(segments=18, ring_count=12, radius=0.38, location=(sx, 0, 0.38))
            sp = bpy.context.active_object
            sp.data.materials.append(mat_cherry)
            for p in sp.data.polygons:
                p.use_smooth = True
            sp.parent = root
            st = add_cylinder(f"{name}_St_{sx}", (sx * 0.5, 0, 0.92), 0.06, 0.72, mat_stem,
                              rot=(0, math.radians(-22 if sx < 0 else 22), 0), bevel=0.01)
            st.parent = root
    elif fruit_type == "orange":
        bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=14, radius=0.55, location=(0, 0, 0.55))
        sp = bpy.context.active_object
        sp.scale = (1.05, 1.05, 0.92)
        sp.data.materials.append(mat_orange)
        for p in sp.data.polygons:
            p.use_smooth = True
        sp.parent = root
        leaf = add_box(f"{name}_Leaf", (0.18, 0, 1.10), (0.35, 0.16, 0.06), mat_stem, rot=(0, math.radians(-20), 0), bevel=0.02)
        leaf.parent = root
    elif fruit_type == "banana":
        ban = add_capsule_part(f"{name}_Ban", (0, 0, 0.55), 0.22, 1.25, 18, 11, rotation=(0, math.radians(38), 0))
        ban.data.materials.append(mat_banana)
        ban.parent = root
    else:  # watermelon slice
        wedge = add_cylinder(f"{name}_MelonWedge", (0, 0, 0.45), 0.65, 0.26, mat_melon, rot=(math.radians(90), 0, 0), vertices=18, bevel=0.04)
        wedge.scale = (1.0, 0.65, 1.0)
        wedge.parent = root
        rind = add_cylinder(f"{name}_Rind", (0, 0, 0.40), 0.70, 0.20, mat_stem, rot=(math.radians(90), 0, 0), vertices=18, bevel=0.03)
        rind.scale = (1.0, 0.62, 1.0)
        rind.parent = root
    return root


def build_level_06_memory_logic():
    clear_scene()
    setup_candy_sky_lighting(slime_z=-3.5, slime_size=260.0)

    mat_purple = make_vinyl_material("Mat_Purple", (0.48, 0.22, 0.90), roughness=0.30, coat=0.45)
    mat_cyan = make_vinyl_material("Mat_Cyan", (0.08, 0.80, 0.94), roughness=0.28, coat=0.5)
    mat_pink = make_vinyl_material("Mat_Pink", (0.98, 0.22, 0.56), roughness=0.28, coat=0.5)
    mat_yellow = make_vinyl_material("Mat_Yellow", (1.0, 0.82, 0.10), roughness=0.28, coat=0.5)
    mat_white = make_vinyl_material("Mat_White", (0.96, 0.97, 0.99), roughness=0.22, coat=0.55)
    mat_screen = make_vinyl_material("Mat_Screen", (0.14, 0.16, 0.28), roughness=0.14, coat=0.75,
                                     emission=(0.12, 0.14, 0.25), emission_strength=0.4)

    tile_mats = [mat_cyan, mat_pink, mat_yellow, mat_purple]
    fruits = ["cherry", "orange", "banana", "melon"]

    # Outer Frame Rim
    add_box("Mem_RimN", (0, 10.6, 0.2), (22.0, 1.2, 1.2), mat_purple, bevel=0.14)
    add_box("Mem_RimS", (0, -10.6, 0.2), (22.0, 1.2, 1.2), mat_purple, bevel=0.14)
    add_box("Mem_RimW", (-10.6, 0, 0.2), (1.2, 22.0, 1.2), mat_purple, bevel=0.14)
    add_box("Mem_RimE", (10.6, 0, 0.2), (1.2, 22.0, 1.2), mat_purple, bevel=0.14)

    # 4x4 Grid of Memory Tiles (2 knocked out!)
    spacing = 4.9
    pattern = [
        [0, 1, 2, 3],
        [2, 0, 3, 1],
        [1, 3, 0, 2],
        [3, 2, 1, 0],
    ]
    for r in range(4):
        for c in range(4):
            if (r == 1 and c == 3) or (r == 2 and c == 0):
                continue  # Wrong tiles already dropped!
            tx = -1.5 * spacing + c * spacing
            ty = -1.5 * spacing + r * spacing
            f_idx = pattern[r][c]
            add_box(f"MemTile_{r}_{c}", (tx, ty, 0.0), (4.4, 4.4, 0.75), tile_mats[f_idx], bevel=0.12)
            # White inner disc pad
            add_cylinder(f"MemPad_{r}_{c}", (tx, ty, 0.40), 1.45, 0.10, mat_white, bevel=0.02)
            add_fruit_icon(f"MemFruit_{r}_{c}", (tx, ty, 0.46), fruits[f_idx], scale=0.85)

    # Giant Jumbotron Arch at North end displaying TARGET FRUIT (Cherry!)
    add_cylinder("Jumbo_PostL", (-7.5, 13.5, 3.8), 0.65, 8.0, mat_yellow, bevel=0.08)
    add_cylinder("Jumbo_PostR", (7.5, 13.5, 3.8), 0.65, 8.0, mat_yellow, bevel=0.08)
    add_box("Jumbo_Frame", (0, 13.5, 7.6), (17.5, 1.4, 6.2), mat_pink, bevel=0.18)
    add_box("Jumbo_Screen", (0, 12.75, 7.6), (15.2, 0.3, 4.8), mat_screen, bevel=0.06)
    target_cherry = add_fruit_icon("Jumbo_TargetFruit", (0, 12.2, 6.5), "cherry", scale=2.1)
    target_cherry.rotation_euler = (0, 0, 0)

    # Beans scrambling onto safe Cherry tiles!
    mem_beans = [
        ("MemBean_1", (-1.5 * spacing + 0.5, -1.5 * spacing - 0.6, 0.40), 0.2, (0.98, 0.16, 0.52), (1.0, 0.94, 0.96), True),
        ("MemBean_2", (-0.5 * spacing - 0.8, 0.5 * spacing + 0.7, 0.40), -0.4, (0.06, 0.80, 0.94), (1.0, 0.86, 0.12), False),
        ("MemBean_3", (0.5 * spacing + 0.7, -0.5 * spacing - 0.5, 0.40), 0.6, (0.18, 0.84, 0.46), (1.0, 0.78, 0.10), True),
        ("MemBean_4", (1.5 * spacing - 0.6, 1.5 * spacing + 0.6, 0.40), -0.9, (1.00, 0.78, 0.08), (0.98, 0.20, 0.50), True),
    ]
    for bn, bl, br, bc, bnd, up in mem_beans:
        add_quick_bean(bn, bl, br, bc, bnd, arms_up=up)

    for idx, cl in enumerate([((-16, 8, 6), 1.8), ((17, 10, 8), 2.0), ((-15, -10, 5), 1.6), ((16, -9, 6), 1.7)]):
        add_cloud(f"MemCloud_{idx}", cl[0], cl[1])

    blend_path = os.path.join(LEVEL_DIR, "level_06_memory_logic.blend")
    glb_path = os.path.join(LEVEL_DIR, "level_06_memory_logic.glb")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    bpy.ops.export_scene.gltf(filepath=glb_path, export_format='GLB')

    cam_data = bpy.data.cameras.new("MemCam")
    cam_data.lens = 30
    cam_data.clip_end = 500
    cam = bpy.data.objects.new("MemCam", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = (-16.0, -24.5, 19.5)
    cam.rotation_euler = (Vector((0, 2.5, 2.5)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam

    bpy.context.scene.render.engine = 'BLENDER_EEVEE'
    bpy.context.scene.render.resolution_x = 1600
    bpy.context.scene.render.resolution_y = 900
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "10_level_06_memory_logic.png")
    bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    print("Building Level 04: Slime Ascent...")
    build_level_04_slime_climb()
    print("Building Level 05: Fall Ball Stadium...")
    build_level_05_team_soccer()
    print("Building Level 06: Fruit Memory Grid...")
    build_level_06_memory_logic()
    print("ALL NEW LEVELS BUILT AND RENDERED!")
