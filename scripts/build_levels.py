"""
Builds 3 complete Fall Guys-inspired 3D level scenes, a Modular Obstacle Kit,
and a showcase render of the downloaded CC0 character assets.
Exports .blend and .glb files plus high-resolution EEVEE renders.
"""

import math
import os
import sys
import random
import bpy
import bmesh
from mathutils import Vector, Euler

WORKSPACE = "/Users/swastik/Documents/fall guys"
SCRIPTS_DIR = os.path.join(WORKSPACE, "scripts")
LEVEL_DIR = os.path.join(WORKSPACE, "levels")
OBS_DIR = os.path.join(WORKSPACE, "assets", "obstacles")
RENDER_DIR = os.path.join(WORKSPACE, "renders")
DOWNLOAD_DIR = os.path.join(WORKSPACE, "assets", "downloaded")

os.makedirs(LEVEL_DIR, exist_ok=True)
os.makedirs(OBS_DIR, exist_ok=True)
os.makedirs(RENDER_DIR, exist_ok=True)

sys.path.insert(0, SCRIPTS_DIR)
from build_bean_character import add_capsule_part, make_vinyl_material


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def set_standard_color():
    bpy.context.scene.view_settings.view_transform = 'Standard'


def setup_candy_sky_lighting(slime_z=-3.5, slime_size=260.0):
    scene = bpy.context.scene
    scene.view_settings.view_transform = 'Standard'

    world = bpy.data.worlds.new("FallWorld")
    scene.world = world
    world.use_nodes = True
    nt = world.node_tree
    bg = nt.nodes.get("Background")
    if bg:
        bg.inputs["Color"].default_value = (0.38, 0.78, 1.0, 1.0)
        bg.inputs["Strength"].default_value = 0.55

    # Sun key
    sun_data = bpy.data.lights.new("KeySun", type='SUN')
    sun_data.energy = 3.6
    sun_data.angle = math.radians(5)
    sun = bpy.data.objects.new("KeySun", sun_data)
    bpy.context.collection.objects.link(sun)
    sun.rotation_euler = (math.radians(46), math.radians(16), math.radians(-38))

    # Soft sky bounce light
    bounce_data = bpy.data.lights.new("BounceLight", type='SUN')
    bounce_data.energy = 0.85
    bounce_data.color = (1.0, 0.72, 0.90)
    bounce = bpy.data.objects.new("BounceLight", bounce_data)
    bpy.context.collection.objects.link(bounce)
    bounce.rotation_euler = (math.radians(130), math.radians(-20), math.radians(45))

    # Pink Slime Ocean below
    bpy.ops.mesh.primitive_plane_add(size=slime_size, location=(0, 30, slime_z))
    slime = bpy.context.active_object
    slime.name = "Slime_Ocean"
    mat_slime = make_vinyl_material(
        "Mat_PinkSlime",
        color=(0.98, 0.22, 0.62),
        roughness=0.14,
        coat=0.85,
        emission=(0.95, 0.18, 0.58),
        emission_strength=0.35,
    )
    slime.data.materials.append(mat_slime)
    return slime


def add_box(name, loc, size, mat, rot=(0, 0, 0), bevel=0.08):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel > 0:
        bev = obj.modifiers.new("Bevel", 'BEVEL')
        bev.width = bevel
        bev.segments = 2
        bpy.ops.object.modifier_apply(modifier="Bevel")
    obj.data.materials.append(mat)
    for p in obj.data.polygons:
        p.use_smooth = True
    return obj


def add_cylinder(name, loc, radius, depth, mat, rot=(0, 0, 0), vertices=36, bevel=0.05):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=loc, rotation=rot)
    obj = bpy.context.active_object
    obj.name = name
    if bevel > 0:
        bev = obj.modifiers.new("Bevel", 'BEVEL')
        bev.width = bevel
        bev.segments = 2
        bpy.ops.object.modifier_apply(modifier="Bevel")
    obj.data.materials.append(mat)
    for p in obj.data.polygons:
        p.use_smooth = True
    return obj


def add_cloud(name, loc, scale=1.0):
    mat_cloud = bpy.data.materials.get("Mat_Cloud")
    if mat_cloud is None:
        mat_cloud = make_vinyl_material("Mat_Cloud", (0.98, 0.99, 1.0), roughness=0.65, coat=0.05,
                                        emission=(1.0, 1.0, 1.0), emission_strength=0.15)
    root = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(root)
    root.location = loc
    root.scale = (scale, scale, scale)
    puffs = [
        ((0, 0, 0), 1.4),
        ((-1.2, 0.1, -0.2), 1.05),
        ((1.25, -0.1, -0.15), 1.1),
        ((-0.5, 0.7, -0.1), 0.95),
        ((0.6, -0.6, -0.2), 0.9),
    ]
    for idx, (ploc, rad) in enumerate(puffs):
        bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, radius=rad, location=ploc)
        sp = bpy.context.active_object
        sp.name = f"{name}_Puff_{idx}"
        sp.scale = (1.15, 1.0, 0.72)
        sp.data.materials.append(mat_cloud)
        for p in sp.data.polygons:
            p.use_smooth = True
        sp.parent = root
    return root


def add_quick_bean(name, loc, rot_z=0.0, body_col=(0.98, 0.15, 0.50), band_col=(1.0, 0.95, 0.98),
                   arms_up=False, with_crown=False):
    """Lightweight unrigged high-polish bean character for populating level previews."""
    root = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(root)
    root.location = loc
    root.rotation_euler = (0, 0, rot_z)

    mat_b = make_vinyl_material(f"{name}_Body", body_col, roughness=0.30, coat=0.45)
    mat_band = make_vinyl_material(f"{name}_Band", band_col, roughness=0.32, coat=0.35)
    mat_face = make_vinyl_material(f"{name}_Face", (0.97, 0.84, 0.74), roughness=0.25, coat=0.4)
    mat_eye = make_vinyl_material(f"{name}_Eye", (0.05, 0.05, 0.08), roughness=0.1, coat=0.8)

    torso = add_capsule_part(f"{name}_Torso", (0, 0, 0.92), 0.45, 1.32, 24, 15, scale=(1.0, 0.88, 1.0))
    for v in torso.data.vertices:
        z_norm = (v.co.z + 0.66) / 1.32
        taper = 1.0 - 0.12 * max(0.0, z_norm - 0.45)
        v.co.x *= taper
        v.co.y *= taper
    torso.data.materials.append(mat_b)

    # Clean distinct raised belt/shorts band (no z-fighting)
    band = add_capsule_part(f"{name}_Band", (0, 0, 0.58), 0.468, 0.86, 24, 13, scale=(1.01, 0.89, 0.58))
    band.data.materials.append(mat_band)

    face = add_capsule_part(f"{name}_Face", (0, -0.35, 1.18), 0.22, 0.44, 22, 13, scale=(1.04, 0.42, 0.82))
    face.data.materials.append(mat_face)

    parts = [torso, band, face]
    for sx in (-0.09, 0.09):
        eye = add_capsule_part(f"{name}_Eye_{sx:.2f}", (sx, -0.438, 1.20), 0.04, 0.13, 14, 9, scale=(0.85, 0.55, 1.0))
        eye.data.materials.append(mat_eye)
        parts.append(eye)

    for sx in (-0.18, 0.18):
        leg = add_capsule_part(f"{name}_Leg_{sx:.2f}", (sx, 0, 0.24), 0.12, 0.46, 16, 9)
        leg.data.materials.append(mat_band)
        foot = add_capsule_part(f"{name}_Foot_{sx:.2f}", (sx, -0.05, 0.08), 0.11, 0.28, 16, 9, rotation=(math.radians(90), 0, 0))
        foot.data.materials.append(mat_b)
        parts.extend([leg, foot])

    arm_ang = math.radians(128 if arms_up else 34)
    for sign in (-1.0, 1.0):
        arm_len = 0.46
        cx = sign * 0.42 + sign * math.sin(arm_ang) * (arm_len * 0.42)
        cz = 0.96 - math.cos(arm_ang) * (arm_len * 0.42)
        arm = add_capsule_part(f"{name}_Arm_{sign}", (cx, 0, cz), 0.10, arm_len, 16, 9, rotation=(0, -sign * arm_ang, 0))
        arm.data.materials.append(mat_b)
        hx = sign * 0.42 + sign * math.sin(arm_ang) * (arm_len * 0.86)
        hz = 0.96 - math.cos(arm_ang) * (arm_len * 0.86)
        hand = add_capsule_part(f"{name}_Hand_{sign}", (hx, 0, hz), 0.112, 0.22, 14, 9)
        hand.data.materials.append(mat_band)
        parts.extend([arm, hand])

    if with_crown:
        mat_g = make_vinyl_material(f"{name}_Gold", (1.0, 0.78, 0.08), roughness=0.16, coat=0.75,
                                    emission=(1.0, 0.75, 0.1), emission_strength=0.2)
        crown = add_cylinder(f"{name}_Crown", (0, 0, 1.68), 0.22, 0.20, mat_g, vertices=18, bevel=0.02)
        parts.append(crown)

    for p in parts:
        p.parent = root
    return root


def build_arch(name, loc, width, height, mat_post, mat_banner, checkered=False, mat_white=None, mat_dark=None):
    root = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(root)
    root.location = loc
    for sx in (-width * 0.5, width * 0.5):
        p = add_cylinder(f"{name}_Post_{sx:.1f}", (sx, 0, height * 0.5), 0.55, height, mat_post, bevel=0.08)
        p.parent = root
        cap = add_cylinder(f"{name}_Cap_{sx:.1f}", (sx, 0, height + 0.15), 0.70, 0.35, mat_banner, bevel=0.06)
        cap.parent = root
    beam = add_box(f"{name}_Beam", (0, 0, height + 0.4), (width + 1.4, 1.2, 1.25), mat_banner, bevel=0.14)
    beam.parent = root
    if checkered and mat_white and mat_dark:
        cols = 10
        cw = (width - 0.4) / cols
        for i in range(cols):
            m = mat_white if i % 2 == 0 else mat_dark
            tx = -((cols - 1) * 0.5) * cw + i * cw
            tile = add_box(f"{name}_Chk_{i}", (tx, -0.62, height + 0.4), (cw * 0.94, 0.08, 0.85), m, bevel=0.02)
            tile.parent = root
    return root


def build_crown(name, loc, scale=1.0):
    mat_gold = make_vinyl_material(f"{name}_Gold", (1.0, 0.80, 0.08), roughness=0.14, coat=0.8,
                                   emission=(1.0, 0.72, 0.05), emission_strength=0.35)
    mat_gem = make_vinyl_material(f"{name}_Gem", (0.98, 0.16, 0.52), roughness=0.10, coat=0.9,
                                  emission=(0.98, 0.16, 0.52), emission_strength=0.4)
    root = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(root)
    root.location = loc
    root.scale = (scale, scale, scale)

    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=24, radius1=0.95, radius2=1.22, depth=0.95)
    m = bpy.data.meshes.new(f"{name}_Base")
    bm.to_mesh(m)
    bm.free()
    base = bpy.data.objects.new(f"{name}_Base", m)
    bpy.context.collection.objects.link(base)
    base.data.materials.append(mat_gold)
    for p in base.data.polygons:
        p.use_smooth = True
    base.parent = root

    for i in range(6):
        ang = i * (2 * math.pi / 6)
        tip = add_capsule_part(f"{name}_Tip_{i}", (1.12 * math.cos(ang), 1.12 * math.sin(ang), 0.62), 0.18, 0.42, 16, 9)
        tip.data.materials.append(mat_gold)
        tip.parent = root
        gem = add_capsule_part(f"{name}_Gem_{i}", (1.06 * math.cos(ang), 1.06 * math.sin(ang), 0.15), 0.12, 0.24, 12, 7)
        gem.data.materials.append(mat_gem)
        gem.parent = root
    return root


def build_level_01_race():
    clear_scene()
    setup_candy_sky_lighting(slime_z=-3.5, slime_size=280.0)

    # Palette Materials
    mat_cyan = make_vinyl_material("Mat_Cyan", (0.08, 0.78, 0.94), roughness=0.30, coat=0.45)
    mat_pink = make_vinyl_material("Mat_Pink", (0.98, 0.20, 0.56), roughness=0.28, coat=0.5)
    mat_yellow = make_vinyl_material("Mat_Yellow", (1.0, 0.80, 0.10), roughness=0.28, coat=0.5)
    mat_purple = make_vinyl_material("Mat_Purple", (0.48, 0.22, 0.90), roughness=0.32, coat=0.4)
    mat_mint = make_vinyl_material("Mat_Mint", (0.20, 0.88, 0.62), roughness=0.32, coat=0.4)
    mat_white = make_vinyl_material("Mat_White", (0.96, 0.97, 0.99), roughness=0.26, coat=0.5)
    mat_dark = make_vinyl_material("Mat_Dark", (0.14, 0.16, 0.24), roughness=0.30, coat=0.4)
    mat_orange = make_vinyl_material("Mat_Orange", (1.0, 0.46, 0.12), roughness=0.28, coat=0.5)

    # 1. Start Pad (y = 0 .. 8)
    add_box("Start_Deck", (0, 4, -0.5), (14, 9, 1.0), mat_cyan, bevel=0.14)
    add_box("Start_Trim_L", (-7.1, 4, 0.25), (0.6, 9.2, 0.8), mat_yellow, bevel=0.1)
    add_box("Start_Trim_R", (7.1, 4, 0.25), (0.6, 9.2, 0.8), mat_yellow, bevel=0.1)
    # Checkered start strip
    for ix in range(10):
        for iy in range(2):
            m = mat_white if (ix + iy) % 2 == 0 else mat_dark
            add_box(f"StartChk_{ix}_{iy}", (-5.4 + ix * 1.2, 6.4 + iy * 1.1, 0.04), (1.15, 1.05, 0.08), m, bevel=0.01)
    build_arch("Start_Arch", (0, 7.6, 0), 12.6, 5.2, mat_pink, mat_yellow, checkered=False)

    # 2. Zone 1: Dual Spinning Turntables + Bumper Deck (y = 9.5 .. 26)
    add_box("Turntable_Deck", (0, 17.5, -0.65), (15.5, 17, 0.9), mat_purple, bevel=0.14)
    for idx, (tx, ty, col_m) in enumerate([(-3.3, 14.0, mat_pink), (3.3, 14.0, mat_yellow), (0.0, 21.0, mat_cyan)]):
        add_cylinder(f"Turntable_{idx}", (tx, ty, 0.0), 3.6, 0.42, col_m, vertices=40, bevel=0.06)
        add_cylinder(f"Turntable_Hub_{idx}", (tx, ty, 0.35), 0.75, 0.5, mat_white, vertices=24, bevel=0.05)
        # Arrow stripe on disc
        add_box(f"Turntable_Stripe_{idx}", (tx, ty + 1.3, 0.22), (0.55, 2.2, 0.06), mat_white, bevel=0.02)

    # Bouncy Bumper Pillars
    for idx, (bx, by) in enumerate([(-5.2, 18.5), (5.2, 18.5), (-3.8, 24.5), (3.8, 24.5)]):
        add_cylinder(f"Bumper_Base_{idx}", (bx, by, 0.55), 0.85, 1.1, mat_pink, bevel=0.08)
        add_cylinder(f"Bumper_Ring_{idx}", (bx, by, 0.85), 0.96, 0.32, mat_yellow, bevel=0.06)

    # 3. Zone 2: Door Dash Wall (y = 26.5 .. 34.5)
    add_box("Door_Deck", (0, 30.5, -0.5), (15.5, 8.5, 1.0), mat_mint, bevel=0.14)
    # 5 pillars framing 4 doorways
    pillar_xs = [-6.6, -3.3, 0.0, 3.3, 6.6]
    for i, px in enumerate(pillar_xs):
        add_box(f"DoorPillar_{i}", (px, 31.0, 2.2), (0.9, 1.1, 4.4), mat_purple, bevel=0.1)
    add_box("Door_Header", (0, 31.0, 4.7), (14.4, 1.3, 1.0), mat_pink, bevel=0.12)
    # 4 Doors (door #2 knocked open!)
    door_xs = [-4.95, -1.65, 1.65, 4.95]
    for i, dx in enumerate(door_xs):
        if i == 1:
            # Knocked down/open door!
            add_box(f"DoorPanel_{i}_Broken", (dx, 32.8, 0.28), (2.2, 3.4, 0.28), mat_yellow, rot=(math.radians(82), 0, math.radians(12)), bevel=0.05)
        else:
            add_box(f"DoorPanel_{i}", (dx, 31.0, 1.95), (2.25, 0.34, 3.8), mat_orange if i % 2 == 0 else mat_yellow, bevel=0.06)
            add_box(f"DoorStripe_{i}", (dx, 30.8, 1.95), (1.7, 0.08, 0.6), mat_white, bevel=0.02)

    # 4. Zone 3: Big Yeetus Hammers + Bounce Drums + Tilting See-Saw (y = 35 .. 54)
    add_box("Hammer_Deck", (0, 43.0, -0.5), (13.5, 16.5, 1.0), mat_cyan, bevel=0.14)
    add_box("Hammer_Rail_L", (-6.9, 43.0, 0.4), (0.6, 16.5, 1.0), mat_pink, bevel=0.1)
    add_box("Hammer_Rail_R", (6.9, 43.0, 0.4), (0.6, 16.5, 1.0), mat_pink, bevel=0.1)

    # 2 Giant Swinging Hammer Arches
    for h_idx, (hx, hy, tilt) in enumerate([(-2.8, 40.5, 28), (2.8, 46.5, -32)]):
        add_cylinder(f"HammerGantry_L_{h_idx}", (hx - 2.6, hy, 2.8), 0.35, 5.6, mat_purple, bevel=0.05)
        add_cylinder(f"HammerGantry_R_{h_idx}", (hx + 2.6, hy, 2.8), 0.35, 5.6, mat_purple, bevel=0.05)
        add_box(f"HammerBeam_{h_idx}", (hx, hy, 5.6), (5.8, 0.7, 0.7), mat_yellow, bevel=0.08)
        # Pivot + Hammer head swung dynamically
        ang = math.radians(tilt)
        arm_len = 3.5
        arm_mid = (hx + math.sin(ang) * 1.75, hy, 5.4 - math.cos(ang) * 1.75)
        add_cylinder(f"HammerShaft_{h_idx}", arm_mid, 0.22, arm_len, mat_white, rot=(0, -ang, 0), bevel=0.03)
        head_pos = (hx + math.sin(ang) * arm_len, hy, 5.4 - math.cos(ang) * arm_len)
        add_cylinder(f"HammerHead_{h_idx}", head_pos, 0.78, 2.1, mat_pink, rot=(math.radians(90), 0, 0), bevel=0.08)
        add_cylinder(f"HammerBand_{h_idx}", head_pos, 0.84, 0.5, mat_yellow, rot=(math.radians(90), 0, 0), bevel=0.05)

    # 2 Bounce Drums
    for b_idx, (bx, by) in enumerate([(3.6, 39.5), (-3.6, 47.0)]):
        add_cylinder(f"BounceBase_{b_idx}", (bx, by, 0.35), 1.5, 0.7, mat_purple, bevel=0.06)
        add_cylinder(f"BounceTop_{b_idx}", (bx, by, 0.75), 1.38, 0.24, mat_yellow, bevel=0.05)

    # Tilting See-Saw Bridge (y = 51.5 .. 57.5)
    add_cylinder("SeeSaw_Pivot", (0, 54.5, 0.2), 0.5, 9.0, mat_dark, rot=(0, math.radians(90), 0), bevel=0.04)
    add_box("SeeSaw_Plank", (0, 54.5, 0.85), (8.2, 5.6, 0.45), mat_pink, rot=(0, math.radians(-10), 0), bevel=0.08)
    add_box("SeeSaw_Stripe", (0, 54.5, 1.10), (0.6, 5.4, 0.08), mat_yellow, rot=(0, math.radians(-10), 0), bevel=0.02)

    # 5. Zone 4: Ascending Ramp & Checkered Finish Area (y = 58.5 .. 74)
    add_box("Slope_Ramp", (0, 62.5, 1.25), (12.0, 9.0, 0.8), mat_orange, rot=(math.radians(14), 0, 0), bevel=0.12)
    for s_idx in range(3):
        add_box(f"Chevron_{s_idx}", (0, 60.0 + s_idx * 2.4, 1.1 + s_idx * 0.6), (3.5, 0.6, 0.1), mat_white,
                rot=(math.radians(14), 0, 0), bevel=0.02)

    add_box("Finish_Deck", (0, 71.0, 2.0), (14.5, 10.0, 1.0), mat_cyan, bevel=0.14)
    for ix in range(10):
        for iy in range(2):
            m = mat_white if (ix + iy) % 2 == 0 else mat_dark
            add_box(f"FinishChk_{ix}_{iy}", (-5.4 + ix * 1.2, 67.2 + iy * 1.1, 2.54), (1.15, 1.05, 0.08), m, bevel=0.01)

    build_arch("Finish_Arch", (0, 68.2, 2.5), 13.0, 5.6, mat_yellow, mat_pink, checkered=True, mat_white=mat_white, mat_dark=mat_dark)
    add_cylinder("Crown_Pedestal", (0, 73.2, 3.0), 1.7, 1.0, mat_purple, bevel=0.1)
    build_crown("Finish_Crown", (0, 73.2, 4.6), scale=1.05)

    # 6. Surrounding Sky Clouds
    cloud_spots = [
        ((-16, 10, 4), 1.6), ((17, 16, 6), 1.8), ((-18, 32, 7), 2.1),
        ((16, 38, 3.5), 1.5), ((-17, 56, 8), 2.0), ((18, 62, 7), 1.9),
        ((-12, 78, 9), 2.2), ((13, 82, 6), 1.7),
    ]
    for idx, (cloc, cscale) in enumerate(cloud_spots):
        add_cloud(f"SkyCloud_{idx}", cloc, cscale)

    # 7. Populate with Racing Beans for Scale & Life!
    racers = [
        ("Racer_1", (-2.0, 9.8, 0.22), 0.15, (0.98, 0.14, 0.48), (1.0, 0.94, 0.96), True, False),
        ("Racer_2", (2.8, 15.2, 0.22), -0.30, (0.06, 0.78, 0.92), (1.0, 0.88, 0.12), False, False),
        ("Racer_3", (-1.6, 33.2, 0.02), 0.10, (1.0, 0.74, 0.08), (0.98, 0.22, 0.50), True, False),
        ("Racer_4", (1.2, 42.5, 0.02), -0.15, (0.55, 0.22, 0.96), (0.30, 0.92, 0.70), False, False),
        ("Racer_5", (-0.8, 54.0, 1.25), 0.05, (0.20, 0.88, 0.58), (1.0, 0.95, 0.40), True, False),
        ("Racer_6", (1.5, 62.5, 2.05), -0.10, (0.98, 0.42, 0.10), (1.0, 0.94, 0.96), False, False),
        ("Racer_Winner", (0.0, 70.6, 2.52), math.radians(180), (0.54, 0.18, 0.96), (1.0, 0.80, 0.10), True, True),
    ]
    for rname, rloc, rrot, bc, bnd, up, crn in racers:
        add_quick_bean(rname, rloc, rrot, bc, bnd, arms_up=up, with_crown=crn)

    # Save .blend and .glb
    blend_path = os.path.join(LEVEL_DIR, "level_01_race_course.blend")
    glb_path = os.path.join(LEVEL_DIR, "level_01_race_course.glb")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    bpy.ops.export_scene.gltf(filepath=glb_path, export_format='GLB')

    # Render Hero Overview Camera
    cam_data = bpy.data.cameras.new("CamOverview")
    cam_data.lens = 30
    cam_data.clip_end = 500
    cam = bpy.data.objects.new("CamOverview", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = (-32.0, -14.0, 26.0)
    cam.rotation_euler = (Vector((0, 38, 1.5)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam

    bpy.context.scene.render.engine = 'BLENDER_EEVEE'
    bpy.context.scene.render.resolution_x = 1600
    bpy.context.scene.render.resolution_y = 900
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "02_level_01_race_course.png")
    bpy.ops.render.render(write_still=True)

    # Render Action Closeup Camera (Player POV past start arch looking down the course)
    cam.location = (0.0, 9.2, 4.2)
    cam.rotation_euler = (Vector((0, 36, 1.8)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    cam_data.lens = 28
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "02b_level_01_closeup.png")
    bpy.ops.render.render(write_still=True)


def build_level_02_hex_final():
    clear_scene()
    setup_candy_sky_lighting(slime_z=-5.5, slime_size=260.0)

    layer_colors = [
        (0.55, 0.20, 0.92),  # Purple (bottom)
        (0.08, 0.80, 0.94),  # Cyan
        (0.98, 0.20, 0.56),  # Hot Pink
        (1.00, 0.48, 0.10),  # Orange
        (1.00, 0.82, 0.10),  # Sunny Yellow (top)
    ]
    mats = [make_vinyl_material(f"HexMat_{i}", c, roughness=0.28, coat=0.5) for i, c in enumerate(layer_colors)]
    mat_rim = make_vinyl_material("Mat_HexRim", (0.96, 0.97, 0.99), roughness=0.25, coat=0.4)

    rng = random.Random(42)
    hex_r = 1.38
    dx = hex_r * 1.78
    dy = hex_r * 1.54

    for layer_idx in range(5):
        z = layer_idx * 3.8
        ring_radius = 4 if layer_idx >= 3 else 5
        for q in range(-ring_radius, ring_radius + 1):
            for r in range(-ring_radius, ring_radius + 1):
                if abs(q + r) > ring_radius:
                    continue
                # Knock out a few random tiles to look like an active match
                if layer_idx in (1, 2, 3, 4) and rng.random() < 0.16 and not (q == 0 and r == 0):
                    continue
                x = dx * (q + r * 0.5)
                y = dy * r
                tile = add_cylinder(f"Hex_{layer_idx}_{q}_{r}", (x, y, z), hex_r * 0.92, 0.48, mats[layer_idx], vertices=6, bevel=0.05)

    # Outer floating stadium halo rings
    for r_idx, (rz, rcol) in enumerate([(2.0, (0.08, 0.80, 0.94)), (10.0, (0.98, 0.20, 0.56))]):
        bpy.ops.mesh.primitive_torus_add(major_radius=17.5, minor_radius=0.35, location=(0, 0, rz))
        tor = bpy.context.active_object
        tor.name = f"ArenaRing_{r_idx}"
        tor.data.materials.append(make_vinyl_material(f"RingMat_{r_idx}", rcol, roughness=0.25, coat=0.5,
                                                      emission=rcol, emission_strength=0.25))
        for p in tor.data.polygons:
            p.use_smooth = True

    # Giant Floating Crown above top tier
    build_crown("Hex_Top_Crown", (0, 0, 18.8), scale=1.55)

    # Clouds around arena
    for idx, ang in enumerate([0, 50, 110, 175, 230, 300]):
        rad = 22.0
        add_cloud(f"HexCloud_{idx}", (rad * math.cos(math.radians(ang)), rad * math.sin(math.radians(ang)), 4 + (idx % 3) * 4), 1.8)

    # Beans leaping across layers
    bean_spots = [
        ("HexBean_1", (0.0, 0.0, 15.44), 0.3, (0.98, 0.15, 0.50), (1.0, 0.92, 0.96), True, True),
        ("HexBean_2", (-2.5, 2.1, 15.44), -0.6, (0.06, 0.80, 0.94), (1.0, 0.86, 0.12), False, False),
        ("HexBean_3", (2.4, -2.0, 11.64), 1.1, (1.0, 0.76, 0.08), (0.98, 0.22, 0.50), True, False),
        ("HexBean_4", (-4.2, -1.8, 7.84), 0.4, (0.55, 0.22, 0.96), (0.96, 0.97, 1.0), False, False),
        ("HexBean_5", (3.6, 3.2, 4.04), -1.2, (0.20, 0.88, 0.60), (1.0, 0.94, 0.38), True, False),
    ]
    for bn, bl, br, bc, bnd, up, cr in bean_spots:
        add_quick_bean(bn, bl, br, bc, bnd, arms_up=up, with_crown=cr)

    blend_path = os.path.join(LEVEL_DIR, "level_02_hex_final.blend")
    glb_path = os.path.join(LEVEL_DIR, "level_02_hex_final.glb")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    bpy.ops.export_scene.gltf(filepath=glb_path, export_format='GLB')

    cam_data = bpy.data.cameras.new("HexCam")
    cam_data.lens = 27
    cam_data.clip_end = 500
    cam = bpy.data.objects.new("HexCam", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = (-27.0, -27.0, 25.5)
    cam.rotation_euler = (Vector((0, 0, 9.2)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam

    bpy.context.scene.render.engine = 'BLENDER_EEVEE'
    bpy.context.scene.render.resolution_x = 1600
    bpy.context.scene.render.resolution_y = 900
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "03_level_02_hex_final.png")
    bpy.ops.render.render(write_still=True)


def build_level_03_survival_ring():
    clear_scene()
    setup_candy_sky_lighting(slime_z=-3.5, slime_size=260.0)

    mat_cyan = make_vinyl_material("Mat_Cyan", (0.08, 0.80, 0.94), roughness=0.28, coat=0.5)
    mat_pink = make_vinyl_material("Mat_Pink", (0.98, 0.20, 0.56), roughness=0.28, coat=0.5)
    mat_yellow = make_vinyl_material("Mat_Yellow", (1.0, 0.82, 0.10), roughness=0.28, coat=0.5)
    mat_purple = make_vinyl_material("Mat_Purple", (0.50, 0.22, 0.92), roughness=0.30, coat=0.45)
    mat_white = make_vinyl_material("Mat_White", (0.96, 0.97, 0.99), roughness=0.25, coat=0.5)

    # 12 Segmented Pie-Wedge Platforms (radius 3.2 .. 12.2)
    wedge_mats = [mat_cyan, mat_pink, mat_yellow]
    num_wedges = 12
    inner_r = 3.2
    outer_r = 12.2
    gap_rad = math.radians(1.6)
    step = (2 * math.pi) / num_wedges

    for i in range(num_wedges):
        if i in (2, 7):  # 2 wedges already dropped into the slime!
            continue
        a0 = i * step + gap_rad
        a1 = (i + 1) * step - gap_rad
        bm = bmesh.new()
        segs = 6
        bot_in, bot_out, top_in, top_out = [], [], [], []
        for s in range(segs + 1):
            ang = a0 + (a1 - a0) * (s / segs)
            ca, sa = math.cos(ang), math.sin(ang)
            bot_in.append(bm.verts.new((inner_r * ca, inner_r * sa, -0.8)))
            bot_out.append(bm.verts.new((outer_r * ca, outer_r * sa, -0.8)))
            top_in.append(bm.verts.new((inner_r * ca, inner_r * sa, 0.0)))
            top_out.append(bm.verts.new((outer_r * ca, outer_r * sa, 0.0)))
        for s in range(segs):
            bm.faces.new((top_in[s], top_out[s], top_out[s + 1], top_in[s + 1]))
            bm.faces.new((bot_in[s + 1], bot_out[s + 1], bot_out[s], bot_in[s]))
            bm.faces.new((top_out[s], bot_out[s], bot_out[s + 1], top_out[s + 1]))
            bm.faces.new((bot_in[s], top_in[s], top_in[s + 1], bot_in[s + 1]))
        bm.faces.new((bot_in[0], bot_out[0], top_out[0], top_in[0]))
        bm.faces.new((top_in[-1], top_out[-1], bot_out[-1], bot_in[-1]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        mesh = bpy.data.meshes.new(f"Wedge_{i}")
        bm.to_mesh(mesh)
        bm.free()
        wobj = bpy.data.objects.new(f"Wedge_{i}", mesh)
        bpy.context.collection.objects.link(wobj)
        wobj.data.materials.append(wedge_mats[i % 3])

    # Central Motorized Hub + Dual Sweeper Beams
    add_cylinder("Center_Hub", (0, 0, 1.0), 2.9, 3.2, mat_purple, vertices=36, bevel=0.12)
    add_cylinder("Center_Hub_Cap", (0, 0, 2.75), 2.3, 0.5, mat_yellow, vertices=36, bevel=0.08)
    build_crown("Hub_Crown", (0, 0, 3.65), scale=0.85)

    # Lower Sweeper Bar (jumpable!)
    add_cylinder("Sweeper_Lower", (0, 0, 0.68), 0.38, 24.5, mat_pink, rot=(0, math.radians(90), math.radians(22)), bevel=0.06)
    # Upper Counter-Sweeper Bar
    add_cylinder("Sweeper_Upper", (0, 0, 1.95), 0.30, 23.0, mat_yellow, rot=(0, math.radians(90), math.radians(-52)), bevel=0.05)

    # Outer Spotlight Towers
    for i in range(4):
        ang = math.radians(45 + i * 90)
        tx, ty = 15.8 * math.cos(ang), 15.8 * math.sin(ang)
        add_cylinder(f"Tower_{i}", (tx, ty, 2.2), 0.6, 8.5, mat_purple, bevel=0.06)
        add_cylinder(f"TowerLamp_{i}", (tx, ty, 6.6), 0.9, 0.7, mat_white, bevel=0.05)

    # Clouds
    for idx, ang in enumerate([15, 85, 145, 215, 285, 335]):
        add_cloud(f"SurvCloud_{idx}", (21 * math.cos(math.radians(ang)), 21 * math.sin(math.radians(ang)), 2 + (idx % 3) * 2.5), 1.65)

    # Beans jumping over sweeper beams
    surv_beans = [
        ("SurvBean_1", (6.5, 2.2, 0.95), 0.5, (0.98, 0.14, 0.48), (1.0, 0.95, 0.98), True, False),
        ("SurvBean_2", (-5.5, 5.2, 0.02), -0.8, (0.06, 0.80, 0.94), (1.0, 0.88, 0.12), False, False),
        ("SurvBean_3", (-6.2, -4.4, 0.82), 1.2, (1.0, 0.76, 0.08), (0.98, 0.22, 0.50), True, False),
        ("SurvBean_4", (4.8, -6.5, 0.02), -2.2, (0.55, 0.22, 0.96), (1.0, 0.80, 0.10), False, True),
        ("SurvBean_5", (0.5, 8.2, 0.02), 2.8, (0.20, 0.88, 0.60), (1.0, 0.94, 0.40), True, False),
    ]
    for bn, bl, br, bc, bnd, up, cr in surv_beans:
        add_quick_bean(bn, bl, br, bc, bnd, arms_up=up, with_crown=cr)

    blend_path = os.path.join(LEVEL_DIR, "level_03_survival_ring.blend")
    glb_path = os.path.join(LEVEL_DIR, "level_03_survival_ring.glb")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    bpy.ops.export_scene.gltf(filepath=glb_path, export_format='GLB')

    cam_data = bpy.data.cameras.new("SurvCam")
    cam_data.lens = 32
    cam_data.clip_end = 500
    cam = bpy.data.objects.new("SurvCam", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = (-20.0, -21.0, 17.0)
    cam.rotation_euler = (Vector((0, 0, 1.0)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam

    bpy.context.scene.render.engine = 'BLENDER_EEVEE'
    bpy.context.scene.render.resolution_x = 1600
    bpy.context.scene.render.resolution_y = 900
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "04_level_03_survival_ring.png")
    bpy.ops.render.render(write_still=True)


def build_modular_obstacle_kit():
    clear_scene()
    setup_candy_sky_lighting(slime_z=-2.5, slime_size=180.0)

    mat_cyan = make_vinyl_material("Mat_Cyan", (0.08, 0.80, 0.94), roughness=0.28, coat=0.5)
    mat_pink = make_vinyl_material("Mat_Pink", (0.98, 0.20, 0.56), roughness=0.28, coat=0.5)
    mat_yellow = make_vinyl_material("Mat_Yellow", (1.0, 0.82, 0.10), roughness=0.28, coat=0.5)
    mat_purple = make_vinyl_material("Mat_Purple", (0.50, 0.22, 0.92), roughness=0.30, coat=0.45)
    mat_white = make_vinyl_material("Mat_White", (0.96, 0.97, 0.99), roughness=0.25, coat=0.5)
    mat_dark = make_vinyl_material("Mat_Dark", (0.14, 0.16, 0.24), roughness=0.30, coat=0.4)

    # Display plinths in a 2x4 grid
    # 1. Turntable
    add_cylinder("Kit_Turntable", (-9, -3, 0.2), 2.4, 0.4, mat_cyan, bevel=0.05)
    add_cylinder("Kit_Turntable_Hub", (-9, -3, 0.5), 0.6, 0.4, mat_white, bevel=0.04)

    # 2. Bumper Pillar
    add_cylinder("Kit_Bumper", (-3, -3, 0.9), 0.85, 1.8, mat_pink, bevel=0.08)
    add_cylinder("Kit_Bumper_Ring", (-3, -3, 1.3), 0.96, 0.35, mat_yellow, bevel=0.05)

    # 3. Bounce Drum
    add_cylinder("Kit_BounceBase", (3, -3, 0.4), 1.5, 0.8, mat_purple, bevel=0.06)
    add_cylinder("Kit_BounceTop", (3, -3, 0.88), 1.38, 0.24, mat_yellow, bevel=0.04)

    # 4. Hex Tile
    add_cylinder("Kit_HexTile", (9, -3, 0.25), 1.7, 0.5, mat_yellow, vertices=6, bevel=0.05)

    # 5. Breakable Door Frame
    add_box("Kit_DoorPillar_L", (-10.4, 4, 1.8), (0.6, 0.8, 3.6), mat_purple, bevel=0.08)
    add_box("Kit_DoorPillar_R", (-7.6, 4, 1.8), (0.6, 0.8, 3.6), mat_purple, bevel=0.08)
    add_box("Kit_DoorTop", (-9, 4, 3.8), (3.6, 0.9, 0.6), mat_pink, bevel=0.08)
    add_box("Kit_DoorPanel", (-9, 4, 1.7), (2.1, 0.28, 3.3), mat_yellow, bevel=0.05)

    # 6. Swinging Hammer
    add_cylinder("Kit_HamL", (-4.8, 4, 2.2), 0.25, 4.4, mat_purple, bevel=0.04)
    add_cylinder("Kit_HamR", (-1.2, 4, 2.2), 0.25, 4.4, mat_purple, bevel=0.04)
    add_box("Kit_HamBeam", (-3, 4, 4.4), (4.2, 0.5, 0.5), mat_yellow, bevel=0.06)
    add_cylinder("Kit_HamShaft", (-3, 4, 2.9), 0.16, 2.8, mat_white, bevel=0.03)
    add_cylinder("Kit_HamHead", (-3, 4, 1.5), 0.62, 1.7, mat_pink, rot=(math.radians(90), 0, 0), bevel=0.06)

    # 7. See-Saw
    add_cylinder("Kit_SeeSawPivot", (3, 4, 0.35), 0.35, 4.2, mat_dark, rot=(0, math.radians(90), 0), bevel=0.03)
    add_box("Kit_SeeSawPlank", (3, 4, 0.85), (4.6, 2.2, 0.32), mat_pink, rot=(0, math.radians(-12), 0), bevel=0.05)

    # 8. Crown & Arch
    build_arch("Kit_FinishArch", (9, 4, 0), 4.4, 3.4, mat_yellow, mat_pink, checkered=True, mat_white=mat_white, mat_dark=mat_dark)
    build_crown("Kit_Crown", (9, 4, 4.8), scale=0.8)

    blend_path = os.path.join(OBS_DIR, "modular_obstacle_kit.blend")
    glb_path = os.path.join(OBS_DIR, "modular_obstacle_kit.glb")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    bpy.ops.export_scene.gltf(filepath=glb_path, export_format='GLB')

    cam_data = bpy.data.cameras.new("KitCam")
    cam_data.lens = 32
    cam = bpy.data.objects.new("KitCam", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = (0, -22.5, 12.8)
    cam.rotation_euler = (Vector((0, 0.5, 1.4)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam

    bpy.context.scene.render.engine = 'BLENDER_EEVEE'
    bpy.context.scene.render.resolution_x = 1600
    bpy.context.scene.render.resolution_y = 900
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "05_modular_obstacle_kit.png")
    bpy.ops.render.render(write_still=True)


def render_downloaded_characters():
    clear_scene()
    setup_candy_sky_lighting(slime_z=-0.2, slime_size=80.0)
    # Replace ocean floor with bright cyan studio platform
    ocean = bpy.data.objects.get("Slime_Ocean")
    if ocean:
        ocean.data.materials[0] = make_vinyl_material("StudioFloor", (0.14, 0.56, 0.88), roughness=0.3, coat=0.4)

    imports = [
        ("Kenney_Starter", os.path.join(DOWNLOAD_DIR, "kenney_starter", "character.glb"), (-4.5, 0, -0.2), 1.8),
        ("Quaternius_Base", os.path.join(DOWNLOAD_DIR, "quaternius_platformer", "Character.glb"), (-1.5, 0, -0.2), 1.0),
        ("Quaternius_King", os.path.join(DOWNLOAD_DIR, "quaternius_characters", "King.glb"), (1.5, 0, -0.2), 1.0),
        ("Quaternius_Space", os.path.join(DOWNLOAD_DIR, "quaternius_characters", "Spacesuit.glb"), (4.5, 0, -0.2), 1.0),
    ]

    for label, path, target_loc, sc in imports:
        if not os.path.exists(path):
            continue
        before = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=path)
        added = [o for o in bpy.data.objects if o not in before]
        roots = [o for o in added if o.parent is None]
        holder = bpy.data.objects.new(label, None)
        bpy.context.collection.objects.link(holder)
        for r in roots:
            r.parent = holder
        holder.location = target_loc
        holder.scale = (sc, sc, sc)

    cam_data = bpy.data.cameras.new("DLCam")
    cam_data.lens = 38
    cam = bpy.data.objects.new("DLCam", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = (0, -11.5, 2.8)
    cam.rotation_euler = (Vector((0, 0, 1.0)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam

    bpy.context.scene.render.engine = 'BLENDER_EEVEE'
    bpy.context.scene.render.resolution_x = 1600
    bpy.context.scene.render.resolution_y = 800
    bpy.context.scene.render.filepath = os.path.join(RENDER_DIR, "06_downloaded_characters.png")
    bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    print("Building Level 01: Race Course...")
    build_level_01_race()
    print("Building Level 02: Hex Final...")
    build_level_02_hex_final()
    print("Building Level 03: Survival Ring...")
    build_level_03_survival_ring()
    print("Building Modular Obstacle Kit...")
    build_modular_obstacle_kit()
    print("Rendering Downloaded CC0 Characters...")
    render_downloaded_characters()
    print("ALL LEVELS AND RENDERS COMPLETE!")
