"""
Builds 4 ambitious, richly detailed Fall Guys-style 3D levels in Blender 5.3:
- Level 07: Skyline Gauntlet (Slime Slide, Donut Bumpers, Rainbow Pendulum Arch, Whirlygig Blades, Spiked Rollers)
- Level 08: Starlight Hoverway (Neon Season-4 Hoverboards, Laser Gates, Star Rings, Holographic Portal)
- Level 09: Treetop Temple (Split-Path Jungle Canopy, Giant Lily Pad Trampolines, Rolling Boulders, Totem Arches)
- Level 10: Royal Blast Finale (3-Ring Detachable Coliseum, Blast Ball Dispensers, Stadium Towers, Center Crown)

Exports .blend + .glb files and renders 1600x900 EEVEE beauty shots.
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


def add_candy_mountains(slime_z=-3.5):
    """Distant striped pastel mountains ringing the horizon."""
    spots = [
        ((-70, 5, slime_z), 26, 46, (0.98, 0.56, 0.76)),
        ((74, 18, slime_z), 30, 52, (0.45, 0.88, 0.80)),
        ((-78, 65, slime_z), 32, 58, (0.50, 0.84, 0.98)),
        ((76, 80, slime_z), 28, 50, (0.98, 0.64, 0.82)),
        ((-42, 130, slime_z), 36, 64, (0.45, 0.88, 0.80)),
        ((46, 135, slime_z), 34, 60, (0.98, 0.56, 0.76)),
    ]
    mat_snow = make_vinyl_material("Mat_MtnSnow", (0.99, 0.99, 1.0), roughness=0.45, coat=0.15)
    for idx, (loc, rad, ht, col) in enumerate(spots):
        mat_m = make_vinyl_material(f"Mat_Mtn_{idx}", col, roughness=0.45, coat=0.2)
        bm = bmesh.new()
        bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=24, radius1=rad, radius2=rad * 0.24, depth=ht)
        m = bpy.data.meshes.new(f"Mtn_{idx}")
        bm.to_mesh(m)
        bm.free()
        obj = bpy.data.objects.new(f"Mtn_{idx}", m)
        bpy.context.collection.objects.link(obj)
        obj.location = (loc[0], loc[1], loc[2] + ht * 0.5)
        obj.data.materials.append(mat_m)
        for p in obj.data.polygons:
            p.use_smooth = True

        bpy.ops.mesh.primitive_uv_sphere_add(segments=18, ring_count=10, radius=rad * 0.28,
                                            location=(loc[0], loc[1], loc[2] + ht))
        cap = bpy.context.active_object
        cap.scale = (1.0, 1.0, 0.55)
        cap.data.materials.append(mat_snow)
        for p in cap.data.polygons:
            p.use_smooth = True


def add_donut_bumper(name, loc, color):
    """4-stack glossy inflatable torus bumper tower."""
    root = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(root)
    root.location = loc
    mat_d = make_vinyl_material(f"{name}_Mat", color, roughness=0.18, coat=0.75)
    mat_pole = make_vinyl_material(f"{name}_Pole", (0.95, 0.96, 0.99), roughness=0.28, coat=0.45)
    pole = add_cylinder(f"{name}_Pole", (0, 0, 1.6), 0.30, 3.2, mat_pole, bevel=0.04)
    pole.parent = root
    for i in range(4):
        bpy.ops.mesh.primitive_torus_add(major_radius=0.72, minor_radius=0.34, location=(0, 0, 0.55 + i * 0.72))
        tor = bpy.context.active_object
        tor.name = f"{name}_Ring_{i}"
        tor.scale = (1.0, 1.0, 1.15)
        tor.data.materials.append(mat_d)
        for p in tor.data.polygons:
            p.use_smooth = True
        tor.parent = root
    return root


def add_safety_fence(name, loc, length, rot_z=0.0):
    root = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(root)
    root.location = loc
    root.rotation_euler = (0, 0, rot_z)
    mat_post = make_vinyl_material("Mat_FencePost", (1.0, 0.58, 0.10), roughness=0.28, coat=0.5)
    mat_rail = make_vinyl_material("Mat_FenceRail", (0.08, 0.82, 0.96), roughness=0.28, coat=0.5)
    cnt = max(2, int(length / 3.2))
    for i in range(cnt + 1):
        py = -length * 0.5 + i * (length / cnt)
        p = add_cylinder(f"{name}_P_{i}", (0, py, 0.8), 0.16, 1.6, mat_post, bevel=0.03)
        p.parent = root
    for rz in (0.55, 1.15, 1.55):
        r = add_cylinder(f"{name}_R_{rz:.1f}", (0, 0, rz), 0.08, length, mat_rail if rz < 1.4 else mat_post,
                         rot=(math.radians(90), 0, 0), bevel=0.01)
        r.parent = root
    return root


def add_rainbow_pendulum_arch(name, loc, width=16.0):
    root = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(root)
    root.location = loc
    cols = [(0.98, 0.20, 0.52), (1.0, 0.54, 0.10), (1.0, 0.84, 0.12), (0.20, 0.86, 0.50), (0.08, 0.78, 0.96), (0.56, 0.24, 0.94)]
    segs = 12
    rad = width * 0.52
    for i in range(segs):
        ang = (i + 0.5) * (math.pi / segs)
        ax = -rad * math.cos(ang)
        az = 1.0 + rad * math.sin(ang)
        mat = make_vinyl_material(f"{name}_ArchMat_{i}", cols[i % len(cols)], roughness=0.22, coat=0.6)
        blk = add_box(f"{name}_Seg_{i}", (ax, 0, az), (1.6, 1.3, 1.3), mat, rot=(0, ang - math.pi * 0.5, 0), bevel=0.14)
        blk.parent = root

    # 2 Giant Swinging Wrecking Balls
    mat_rope = make_vinyl_material(f"{name}_Rope", (0.78, 0.28, 0.96), roughness=0.28, coat=0.45)
    for idx, (bx, tilt, bcol) in enumerate([(-2.8, 22, (0.98, 0.20, 0.56)), (2.8, -26, (0.08, 0.80, 0.96))]):
        ang = math.radians(tilt)
        top = (bx, 0, 8.2)
        blen = 5.4
        mid = (top[0] + math.sin(ang) * blen * 0.5, 0, top[2] - math.cos(ang) * blen * 0.5)
        rope = add_cylinder(f"{name}_Rope_{idx}", mid, 0.16, blen, mat_rope, rot=(0, -ang, 0), bevel=0.02)
        rope.parent = root
        ball_pos = (top[0] + math.sin(ang) * blen, 0, top[2] - math.cos(ang) * blen)
        bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=16, radius=1.35, location=ball_pos)
        ball = bpy.context.active_object
        ball.data.materials.append(make_vinyl_material(f"{name}_Ball_{idx}", bcol, roughness=0.20, coat=0.65))
        for p in ball.data.polygons:
            p.use_smooth = True
        ball.parent = root
    return root


def build_level_07_skyline_gauntlet():
    clear_scene()
    setup_candy_sky_lighting(slime_z=-3.5, slime_size=340.0)
    add_candy_mountains(-3.5)

    mat_cyan = make_vinyl_material("Mat_Cyan", (0.08, 0.80, 0.96), roughness=0.26, coat=0.55)
    mat_pink = make_vinyl_material("Mat_Pink", (0.98, 0.20, 0.56), roughness=0.26, coat=0.55)
    mat_yellow = make_vinyl_material("Mat_Yellow", (1.0, 0.82, 0.10), roughness=0.26, coat=0.55)
    mat_purple = make_vinyl_material("Mat_Purple", (0.48, 0.22, 0.90), roughness=0.30, coat=0.45)
    mat_mint = make_vinyl_material("Mat_Mint", (0.20, 0.88, 0.62), roughness=0.28, coat=0.5)
    mat_orange = make_vinyl_material("Mat_Orange", (1.0, 0.48, 0.10), roughness=0.26, coat=0.55)
    mat_white = make_vinyl_material("Mat_White", (0.96, 0.97, 0.99), roughness=0.22, coat=0.55)
    mat_dark = make_vinyl_material("Mat_Dark", (0.14, 0.16, 0.24), roughness=0.30, coat=0.4)
    mat_slime_track = make_vinyl_material("Mat_SlimeTrack", (0.98, 0.34, 0.72), roughness=0.14, coat=0.85,
                                          emission=(0.95, 0.24, 0.62), emission_strength=0.22)

    # Zone 1: Checkered Start Stadium (y = 0 .. 12)
    add_box("Sky_StartDeck", (0, 6, -0.6), (20, 12, 1.2), mat_cyan, bevel=0.16)
    add_safety_fence("Sky_FenceStartL", (-9.8, 6, 0), 11.5)
    add_safety_fence("Sky_FenceStartR", (9.8, 6, 0), 11.5)
    build_arch("Sky_StartArch", (0, 10.5, 0), 18.0, 5.8, mat_pink, mat_yellow)

    # Zone 2: Slime Slide Valley + Stacked Donut Bumpers + Rainbow Pendulum Arch (y = 12 .. 36)
    add_box("Sky_SlimeValley", (0, 24, -0.6), (19, 24, 1.2), mat_slime_track, bevel=0.16)
    add_safety_fence("Sky_FenceValL", (-9.3, 24, 0), 23.5)
    add_safety_fence("Sky_FenceValR", (9.3, 24, 0), 23.5)
    donut_cols = [(0.96, 0.18, 0.34), (0.50, 0.26, 0.88), (0.28, 0.84, 0.68), (0.98, 0.52, 0.12)]
    donut_spots = [(-5.0, 17), (4.8, 18), (0.0, 22), (-5.5, 26), (5.2, 27), (-2.2, 31), (3.4, 32)]
    for idx, (dx, dy) in enumerate(donut_spots):
        add_donut_bumper(f"Sky_Donut_{idx}", (dx, dy, 0.0), donut_cols[idx % 4])
    add_rainbow_pendulum_arch("Sky_RainbowArch", (0, 28, 0), 18.0)

    # Zone 3: Triple Whirlygig Propeller Turntables (y = 38 .. 64)
    add_box("Sky_WhirlDeck", (0, 51, -0.7), (22, 25, 1.0), mat_purple, bevel=0.16)
    for idx, (wx, wy, wcol) in enumerate([(-5.2, 44, mat_cyan), (5.2, 44, mat_pink), (0.0, 54, mat_yellow)]):
        add_cylinder(f"Whirl_Disc_{idx}", (wx, wy, 0.0), 4.6, 0.5, wcol, vertices=40, bevel=0.06)
        add_cylinder(f"Whirl_Hub_{idx}", (wx, wy, 1.1), 0.9, 2.2, mat_purple, bevel=0.08)
        add_box(f"Whirl_BladeA_{idx}", (wx, wy, 1.25), (8.6, 0.8, 0.8), mat_yellow if idx != 2 else mat_pink, rot=(0, 0, math.radians(25 + idx * 35)), bevel=0.10)
        add_box(f"Whirl_BladeB_{idx}", (wx, wy, 1.25), (0.8, 8.6, 0.8), mat_yellow if idx != 2 else mat_pink, rot=(0, 0, math.radians(25 + idx * 35)), bevel=0.10)

    # Zone 4: Knight's Spiked Log Drawbridge Ascent & Crown Castle (y = 65 .. 92)
    add_box("Sky_Ramp", (0, 72, 1.5), (15, 16, 0.9), mat_orange, rot=(math.radians(14), 0, 0), bevel=0.14)
    add_safety_fence("Sky_RampFenceL", (-7.3, 72, 1.9), 15.0)
    add_safety_fence("Sky_RampFenceR", (7.3, 72, 1.9), 15.0)
    # Spiked Rollers across ramp
    for r_idx, (ry, rz) in enumerate([(68, 1.5), (75, 3.3)]):
        add_cylinder(f"SpikedLog_{r_idx}", (0, ry, rz), 0.72, 13.5, mat_pink, rot=(0, math.radians(90), 0), bevel=0.06)
        for s_i in range(-5, 6):
            add_cylinder(f"LogBand_{r_idx}_{s_i}", (s_i * 1.1, ry, rz), 0.88, 0.28, mat_yellow, rot=(0, math.radians(90), 0), bevel=0.03)

    add_box("Sky_FinishDeck", (0, 85, 3.2), (19, 13, 1.2), mat_mint, bevel=0.16)
    for ix in range(12):
        for iy in range(2):
            m = mat_white if (ix + iy) % 2 == 0 else mat_dark
            add_box(f"SkyFinChk_{ix}_{iy}", (-6.6 + ix * 1.2, 80.5 + iy * 1.1, 3.84), (1.15, 1.05, 0.08), m, bevel=0.01)
    build_arch("Sky_FinishArch", (0, 82.0, 3.8), 16.5, 6.2, mat_yellow, mat_pink, checkered=True, mat_white=mat_white, mat_dark=mat_dark)
    add_cylinder("Sky_CrownPed", (0, 88.0, 4.4), 2.0, 1.2, mat_purple, bevel=0.12)
    build_crown("Sky_FinishCrown", (0, 88.0, 6.2), scale=1.25)

    # Clouds & Costumed Beans
    for idx, cl in enumerate([((-22, 14, 7), 2.0), ((24, 24, 9), 2.2), ((-24, 50, 10), 2.3), ((25, 62, 8), 2.1), ((-20, 88, 12), 2.2)]):
        add_cloud(f"SkyCld_{idx}", cl[0], cl[1])

    beans = [
        ("GBean_1", (-2.2, 19.5, 0.05), 0.2, (0.98, 0.16, 0.52), (1.0, 0.94, 0.96), True, False),
        ("GBean_2", (2.4, 25.0, 0.05), -0.3, (0.08, 0.80, 0.96), (1.0, 0.86, 0.12), False, False),
        ("GBean_3", (-4.8, 45.2, 0.28), 0.1, (0.18, 0.84, 0.46), (1.0, 0.78, 0.10), True, False),
        ("GBean_4", (1.2, 55.5, 0.28), -0.2, (1.00, 0.78, 0.08), (0.98, 0.20, 0.50), True, False),
        ("GBean_5", (0.0, 83.5, 3.84), math.radians(180), (0.54, 0.20, 0.96), (1.0, 0.82, 0.10), True, True),
    ]
    for bn, bl, br, bc, bnd, up, cr in beans:
        add_quick_bean(bn, bl, br, bc, bnd, arms_up=up, with_crown=cr)

    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(LEVEL_DIR, "level_07_skyline_gauntlet.blend"))
    bpy.ops.export_scene.gltf(filepath=os.path.join(LEVEL_DIR, "level_07_skyline_gauntlet.glb"), export_format='GLB')

    cam_data = bpy.data.cameras.new("SkyCam")
    cam_data.lens = 28
    cam_data.clip_end = 600
    cam = bpy.data.objects.new("SkyCam", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = (-36.0, -14.0, 28.0)
    cam.rotation_euler = (Vector((0, 44, 2.0)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam

    bpy.context.scene.render.engine = 'BLENDER_EEVEE'
    bpy.context.scene.render.resolution_x = 1600
    bpy.context.scene.render.resolution_y = 900
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "11_level_07_skyline_gauntlet.png")
    bpy.ops.render.render(write_still=True)

    # Action Close-up right inside Slime Slide Valley looking through the Donut Bumpers & Rainbow Arch!
    cam.location = (0.0, 8.5, 5.2)
    cam.rotation_euler = (Vector((0, 34, 2.8)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    cam_data.lens = 26
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "11b_level_07_closeup.png")
    bpy.ops.render.render(write_still=True)


def build_level_08_starlight_hoverway():
    clear_scene()
    setup_candy_sky_lighting(slime_z=-4.5, slime_size=340.0)
    # Neon Twilight Season-4 Sky!
    bg = bpy.context.scene.world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs["Color"].default_value = (0.14, 0.12, 0.44, 1.0)
        bg.inputs["Strength"].default_value = 0.65

    mat_deck = make_vinyl_material("Mat_NeonDeck", (0.16, 0.18, 0.36), roughness=0.22, coat=0.65)
    mat_cyan = make_vinyl_material("Mat_NeonCyan", (0.04, 0.88, 1.0), roughness=0.16, coat=0.8, emission=(0.04, 0.88, 1.0), emission_strength=0.65)
    mat_pink = make_vinyl_material("Mat_NeonPink", (1.0, 0.16, 0.62), roughness=0.16, coat=0.8, emission=(1.0, 0.16, 0.62), emission_strength=0.65)
    mat_yellow = make_vinyl_material("Mat_NeonYellow", (1.0, 0.86, 0.12), roughness=0.18, coat=0.75, emission=(1.0, 0.82, 0.10), emission_strength=0.45)
    mat_purple = make_vinyl_material("Mat_NeonPurple", (0.52, 0.20, 0.98), roughness=0.24, coat=0.6)

    # Start Station
    add_box("Hov_Start", (0, 5, -0.5), (18, 10, 1.0), mat_deck, bevel=0.14)
    add_box("Hov_StartRimL", (-9.2, 5, 0.1), (0.5, 10, 0.4), mat_cyan, bevel=0.06)
    add_box("Hov_StartRimR", (9.2, 5, 0.1), (0.5, 10, 0.4), mat_pink, bevel=0.06)

    # Glowing Sky-Rail Track & 3 Giant Hoverboard Ferries
    for rx in (-3.2, 3.2):
        add_cylinder(f"SkyRail_{rx}", (rx, 38, -0.8), 0.25, 58.0, mat_cyan, rot=(math.radians(90), 0, 0), bevel=0.02)

    for idx, (hx, hy, hcol) in enumerate([(0.0, 17.0, mat_pink), (0.0, 35.0, mat_purple), (0.0, 53.0, mat_pink)]):
        add_box(f"HoverFerry_{idx}", (hx, hy, 0.0), (14.5, 11.5, 0.8), mat_deck, bevel=0.18)
        add_box(f"HoverGlow_{idx}", (hx, hy, 0.42), (13.6, 10.6, 0.12), hcol, bevel=0.04)
        # Hover Thrusters
        for tx in (-5.5, 5.5):
            add_cylinder(f"Thruster_{idx}_{tx}", (tx, hy, -0.6), 1.1, 0.6, mat_cyan, bevel=0.06)

    # Floating Neon Laser Gate Rings along the skyway
    for g_idx, gy in enumerate([12, 24, 30, 44, 50, 60]):
        bpy.ops.mesh.primitive_torus_add(major_radius=10.5, minor_radius=0.38, location=(0, gy, 3.0), rotation=(math.radians(90), 0, 0))
        ring = bpy.context.active_object
        ring.data.materials.append(mat_cyan if g_idx % 2 == 0 else mat_pink)
        for p in ring.data.polygons:
            p.use_smooth = True
        # Sweeper Laser Bar across gate
        if g_idx in (1, 3, 5):
            add_cylinder(f"LaserBar_{g_idx}", (0, gy, 1.3), 0.24, 15.5, mat_pink, rot=(0, math.radians(90), math.radians(15 if g_idx == 1 else -18)), bevel=0.03)

    # Holographic Finish Portal & Crown
    add_box("Hov_Finish", (0, 69, -0.4), (19, 12, 1.2), mat_deck, bevel=0.16)
    build_arch("Hov_Portal", (0, 66, 0.2), 16.0, 6.2, mat_cyan, mat_pink)
    add_cylinder("Hov_Ped", (0, 71, 0.8), 2.0, 1.1, mat_purple, bevel=0.1)
    build_crown("Hov_Crown", (0, 71, 2.5), scale=1.25)

    for idx, (bx, by, bc, bnd) in enumerate([(-2.2, 16, (0.96, 0.97, 0.99), (1.0, 0.48, 0.10)),
                                            (2.8, 34, (0.98, 0.16, 0.56), (0.04, 0.88, 1.0)),
                                            (-1.5, 53, (0.14, 0.16, 0.28), (0.06, 0.84, 0.96)),
                                            (0.0, 67, (0.54, 0.20, 0.96), (1.0, 0.82, 0.10))]):
        add_quick_bean(f"HovBean_{idx}", (bx, by, 0.50), 0.15 * idx, bc, bnd, arms_up=(idx % 2 == 0), with_crown=(idx == 3))

    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(LEVEL_DIR, "level_08_starlight_hoverway.blend"))
    bpy.ops.export_scene.gltf(filepath=os.path.join(LEVEL_DIR, "level_08_starlight_hoverway.glb"), export_format='GLB')

    cam_data = bpy.data.cameras.new("HovCam")
    cam_data.lens = 28
    cam_data.clip_end = 600
    cam = bpy.data.objects.new("HovCam", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = (-28.0, -10.0, 20.0)
    cam.rotation_euler = (Vector((0, 36, 1.5)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam

    bpy.context.scene.render.engine = 'BLENDER_EEVEE'
    bpy.context.scene.render.resolution_x = 1600
    bpy.context.scene.render.resolution_y = 900
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "12_level_08_starlight_hoverway.png")
    bpy.ops.render.render(write_still=True)


def build_level_09_treetop_temple():
    clear_scene()
    setup_candy_sky_lighting(slime_z=-3.5, slime_size=340.0)
    add_candy_mountains(-3.5)

    mat_wood = make_vinyl_material("Mat_TempleWood", (0.76, 0.44, 0.20), roughness=0.36, coat=0.35)
    mat_gold = make_vinyl_material("Mat_TempleGold", (1.0, 0.78, 0.12), roughness=0.22, coat=0.65)
    mat_lily = make_vinyl_material("Mat_LilyPad", (0.16, 0.84, 0.52), roughness=0.24, coat=0.55)
    mat_lily_rim = make_vinyl_material("Mat_LilyBounce", (0.98, 0.30, 0.64), roughness=0.24, coat=0.55)
    mat_stone = make_vinyl_material("Mat_TempleStone", (0.42, 0.78, 0.86), roughness=0.32, coat=0.4)
    mat_pink = make_vinyl_material("Mat_Pink", (0.98, 0.20, 0.56), roughness=0.26, coat=0.5)

    # Start Temple Deck
    add_box("Tmp_Start", (0, 5, -0.5), (18, 10, 1.0), mat_stone, bevel=0.14)
    build_arch("Tmp_StartArch", (0, 9.0, 0), 16.0, 5.2, mat_wood, mat_gold)

    # Giant Lily Pad Bounce Arena (y = 12 .. 38)
    lily_spots = [
        (-4.5, 16, 0.0, 3.2), (4.5, 16, 0.0, 3.2),
        (0.0, 23, 1.0, 3.6),
        (-5.2, 30, 2.0, 3.2), (5.2, 30, 2.0, 3.2),
        (0.0, 37, 3.0, 3.5),
    ]
    for idx, (lx, ly, lz, lrad) in enumerate(lily_spots):
        add_cylinder(f"LilyPad_{idx}", (lx, ly, lz), lrad, 0.55, mat_lily, vertices=32, bevel=0.06)
        add_cylinder(f"LilyCenter_{idx}", (lx, ly, lz + 0.32), lrad * 0.55, 0.18, mat_lily_rim, vertices=24, bevel=0.03)

    # Split Canopy Log Bridges + Rolling Coconut Boulders (y = 40 .. 66)
    add_box("Tmp_SplitLanding", (0, 43, 2.8), (18, 7, 1.0), mat_wood, bevel=0.14)
    add_box("Tmp_PathL", (-5.5, 55, 3.2), (6.5, 19, 0.8), mat_wood, bevel=0.12)
    add_box("Tmp_PathR", (5.5, 55, 3.2), (6.5, 19, 0.8), mat_wood, bevel=0.12)
    add_safety_fence("Tmp_FenceL", (-8.6, 55, 3.6), 18.0)
    add_safety_fence("Tmp_FenceR", (8.6, 55, 3.6), 18.0)

    # Giant Coconut Boulders & Totem Pillars
    for b_idx, (bx, by) in enumerate([(-5.5, 52), (5.5, 57)]):
        bpy.ops.mesh.primitive_uv_sphere_add(segments=22, ring_count=14, radius=1.35, location=(bx, by, 4.9))
        sp = bpy.context.active_object
        sp.data.materials.append(make_vinyl_material(f"Coco_{b_idx}", (0.52, 0.28, 0.12), roughness=0.35, coat=0.3))
        for p in sp.data.polygons:
            p.use_smooth = True

    # Golden Temple Finish Shrine (y = 66 .. 80)
    add_box("Tmp_Finish", (0, 72, 3.4), (19, 13, 1.2), mat_stone, bevel=0.16)
    build_arch("Tmp_FinishArch", (0, 68.5, 4.0), 16.5, 6.0, mat_gold, mat_pink)
    add_cylinder("Tmp_CrownPed", (0, 74.5, 4.6), 2.1, 1.2, mat_gold, bevel=0.12)
    build_crown("Tmp_Crown", (0, 74.5, 6.4), scale=1.3)

    for idx, cl in enumerate([((-20, 15, 7), 1.9), ((22, 26, 8), 2.1), ((-21, 56, 9), 2.0), ((21, 68, 10), 2.1)]):
        add_cloud(f"TmpCloud_{idx}", cl[0], cl[1])

    for idx, (bx, by, bz, bc, bnd) in enumerate([(-4.5, 16, 0.45, (0.18, 0.84, 0.46), (1.0, 0.78, 0.08)),
                                                (0.0, 23, 1.45, (1.0, 0.48, 0.80), (0.98, 0.20, 0.56)),
                                                (-5.5, 48, 3.62, (0.08, 0.80, 0.96), (1.0, 0.86, 0.12)),
                                                (0.0, 71, 4.02, (1.0, 0.78, 0.08), (0.16, 0.82, 0.46))]):
        add_quick_bean(f"TmpBean_{idx}", (bx, by, bz), 0.2 * idx, bc, bnd, arms_up=True, with_crown=(idx == 3))

    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(LEVEL_DIR, "level_09_treetop_temple.blend"))
    bpy.ops.export_scene.gltf(filepath=os.path.join(LEVEL_DIR, "level_09_treetop_temple.glb"), export_format='GLB')

    cam_data = bpy.data.cameras.new("TmpCam")
    cam_data.lens = 28
    cam_data.clip_end = 600
    cam = bpy.data.objects.new("TmpCam", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = (-32.0, -10.0, 24.0)
    cam.rotation_euler = (Vector((0, 38, 2.5)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam

    bpy.context.scene.render.engine = 'BLENDER_EEVEE'
    bpy.context.scene.render.resolution_x = 1600
    bpy.context.scene.render.resolution_y = 900
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "13_level_09_treetop_temple.png")
    bpy.ops.render.render(write_still=True)


def build_level_10_blast_finale():
    clear_scene()
    setup_candy_sky_lighting(slime_z=-4.5, slime_size=340.0)
    add_candy_mountains(-4.5)

    mat_gold = make_vinyl_material("Mat_Gold", (1.0, 0.80, 0.10), roughness=0.22, coat=0.65)
    mat_pink = make_vinyl_material("Mat_Pink", (0.98, 0.20, 0.56), roughness=0.24, coat=0.55)
    mat_cyan = make_vinyl_material("Mat_Cyan", (0.08, 0.80, 0.96), roughness=0.24, coat=0.55)
    mat_purple = make_vinyl_material("Mat_Purple", (0.48, 0.20, 0.92), roughness=0.26, coat=0.5)
    mat_bomb = make_vinyl_material("Mat_Bomb", (0.12, 0.14, 0.22), roughness=0.18, coat=0.7)
    mat_fuse = make_vinyl_material("Mat_Fuse", (1.0, 0.24, 0.14), roughness=0.15, coat=0.8, emission=(1.0, 0.30, 0.10), emission_strength=0.85)

    # 3 Concentric Detachable Ring Tiers!
    add_cylinder("Blast_Center", (0, 0, 0.0), 5.2, 0.8, mat_gold, vertices=36, bevel=0.08)

    # Middle Ring (8 wedges) & Outer Ring (12 wedges, 2 missing!)
    for ring_idx, (r_in, r_out, n_w, m_mat, skip_set) in enumerate([
        (5.6, 10.6, 8, mat_pink, [3]),
        (11.0, 16.5, 12, mat_cyan, [1, 7]),
    ]):
        step = (2 * math.pi) / n_w
        gap = math.radians(1.8)
        for i in range(n_w):
            if i in skip_set:
                continue
            a0 = i * step + gap
            a1 = (i + 1) * step - gap
            bm = bmesh.new()
            segs = 5
            bi, bo, ti, to = [], [], [], []
            for s in range(segs + 1):
                ang = a0 + (a1 - a0) * (s / segs)
                ca, sa = math.cos(ang), math.sin(ang)
                bi.append(bm.verts.new((r_in * ca, r_in * sa, -0.45)))
                bo.append(bm.verts.new((r_out * ca, r_out * sa, -0.45)))
                ti.append(bm.verts.new((r_in * ca, r_in * sa, 0.40)))
                to.append(bm.verts.new((r_out * ca, r_out * sa, 0.40)))
            for s in range(segs):
                bm.faces.new((ti[s], to[s], to[s + 1], ti[s + 1]))
                bm.faces.new((bi[s + 1], bo[s + 1], bo[s], bi[s]))
                bm.faces.new((to[s], bo[s], bo[s + 1], to[s + 1]))
                bm.faces.new((bi[s], ti[s], ti[s + 1], bi[s + 1]))
            bm.faces.new((bi[0], bo[0], to[0], ti[0]))
            bm.faces.new((ti[-1], to[-1], bo[-1], bi[-1]))
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            mesh = bpy.data.meshes.new(f"BlastWedge_{ring_idx}_{i}")
            bm.to_mesh(mesh)
            bm.free()
            wobj = bpy.data.objects.new(f"BlastWedge_{ring_idx}_{i}", mesh)
            bpy.context.collection.objects.link(wobj)
            wobj.data.materials.append(m_mat)

    # 4 Blast Ball Dispensers & Ticking Proximity Bombs
    for i in range(4):
        ang = math.radians(45 + i * 90)
        dx, dy = 8.0 * math.cos(ang), 8.0 * math.sin(ang)
        add_cylinder(f"Dispenser_{i}", (dx, dy, 0.7), 1.0, 0.6, mat_purple, bevel=0.05)
        bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=14, radius=0.72, location=(dx, dy, 1.72))
        b = bpy.context.active_object
        b.data.materials.append(mat_bomb)
        for p in b.data.polygons:
            p.use_smooth = True
        bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=10, radius=0.22, location=(dx, dy, 2.48))
        f = bpy.context.active_object
        f.data.materials.append(mat_fuse)

    # 4 Coliseum Stadium Towers & Overhead Floating Crown
    for i in range(4):
        ang = math.radians(i * 90)
        tx, ty = 21.0 * math.cos(ang), 21.0 * math.sin(ang)
        add_cylinder(f"ColTower_{i}", (tx, ty, 3.0), 1.1, 11.0, mat_purple, bevel=0.08)
        build_crown(f"TowerCrown_{i}", (tx, ty, 9.4), scale=0.75)

    bpy.ops.mesh.primitive_torus_add(major_radius=21.0, minor_radius=0.45, location=(0, 0, 5.5))
    halo = bpy.context.active_object
    halo.data.materials.append(make_vinyl_material("ColHalo", (1.0, 0.82, 0.10), roughness=0.2, coat=0.6, emission=(1.0, 0.82, 0.10), emission_strength=0.28))
    build_crown("Blast_CenterCrown", (0, 0, 7.5), scale=1.85)

    for idx, ang in enumerate([20, 80, 140, 200, 260, 320]):
        add_cloud(f"ColCloud_{idx}", (27 * math.cos(math.radians(ang)), 27 * math.sin(math.radians(ang)), 4 + (idx % 3) * 3), 1.9)

    for idx, (bx, by, bc, bnd) in enumerate([(2.2, 2.0, (0.98, 0.16, 0.52), (1.0, 0.94, 0.96)),
                                            (-8.0, 2.4, (0.06, 0.80, 0.94), (1.0, 0.88, 0.12)),
                                            (4.5, -12.5, (1.0, 0.78, 0.08), (0.98, 0.22, 0.50)),
                                            (-12.0, -5.5, (0.18, 0.84, 0.46), (1.0, 0.76, 0.08)),
                                            (0.0, -1.8, (0.54, 0.20, 0.96), (1.0, 0.82, 0.10))]):
        add_quick_bean(f"ColBean_{idx}", (bx, by, 0.42), 0.7 * idx, bc, bnd, arms_up=True, with_crown=(idx == 4))

    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(LEVEL_DIR, "level_10_blast_finale.blend"))
    bpy.ops.export_scene.gltf(filepath=os.path.join(LEVEL_DIR, "level_10_blast_finale.glb"), export_format='GLB')

    cam_data = bpy.data.cameras.new("ColCam")
    cam_data.lens = 28
    cam_data.clip_end = 600
    cam = bpy.data.objects.new("ColCam", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = (-29.0, -29.0, 25.0)
    cam.rotation_euler = (Vector((0, 0, 2.0)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam

    bpy.context.scene.render.engine = 'BLENDER_EEVEE'
    bpy.context.scene.render.resolution_x = 1600
    bpy.context.scene.render.resolution_y = 900
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "14_level_10_blast_finale.png")
    bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    print("Building Level 07: Skyline Gauntlet...")
    build_level_07_skyline_gauntlet()
    print("Building Level 08: Starlight Hoverway...")
    build_level_08_starlight_hoverway()
    print("Building Level 09: Treetop Temple...")
    build_level_09_treetop_temple()
    print("Building Level 10: Royal Blast Finale...")
    build_level_10_blast_finale()
    print("ALL 4 AMBITIOUS LEVELS BUILT AND RENDERED!")
