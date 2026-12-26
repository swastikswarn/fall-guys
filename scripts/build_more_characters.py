"""
Builds 6 stylized costumed Fall Guys-style Mini Bean Characters:
1. Astronaut Bean
2. Dino Bean
3. Knight Bean
4. Pineapple Bean
5. Kitty Bean
6. Ninja Bean

Exports individual .blend + .glb files and renders a 6-character lineup.
"""

import math
import os
import sys
import bpy
import bmesh
from mathutils import Vector, Euler

WORKSPACE = "/Users/swastik/Documents/fall guys"
SCRIPTS_DIR = os.path.join(WORKSPACE, "scripts")
CHAR_DIR = os.path.join(WORKSPACE, "assets", "characters")
RENDER_DIR = os.path.join(WORKSPACE, "renders")
os.makedirs(CHAR_DIR, exist_ok=True)
os.makedirs(RENDER_DIR, exist_ok=True)

sys.path.insert(0, SCRIPTS_DIR)
from build_bean_character import add_capsule_part, make_vinyl_material


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def add_box(name, loc, size, mat, rot=(0, 0, 0), bevel=0.04):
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


def add_cone(name, loc, r1, r2, depth, mat, rot=(0, 0, 0), segs=16):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segs, radius1=r1, radius2=r2, depth=depth)
    m = bpy.data.meshes.new(name)
    bm.to_mesh(m)
    bm.free()
    obj = bpy.data.objects.new(name, m)
    bpy.context.collection.objects.link(obj)
    obj.location = loc
    obj.rotation_euler = rot
    obj.data.materials.append(mat)
    for p in obj.data.polygons:
        p.use_smooth = True
    return obj


def create_base_bean(prefix, body_col, pants_col, belt_col, face_col=(0.97, 0.84, 0.74),
                     eye_col=(0.05, 0.05, 0.08), arm_angle_deg=32, arm_up=False):
    root = bpy.data.objects.new(f"{prefix}_Root", None)
    bpy.context.collection.objects.link(root)

    mat_body = make_vinyl_material(f"{prefix}_Body", body_col, roughness=0.30, coat=0.45)
    mat_pants = make_vinyl_material(f"{prefix}_Pants", pants_col, roughness=0.32, coat=0.35)
    mat_belt = make_vinyl_material(f"{prefix}_Belt", belt_col, roughness=0.25, coat=0.5)
    mat_face = make_vinyl_material(f"{prefix}_Face", face_col, roughness=0.26, coat=0.45)
    mat_eye = make_vinyl_material(f"{prefix}_Eye", eye_col, roughness=0.10, coat=0.8)
    mat_shine = make_vinyl_material(f"{prefix}_Shine", (1, 1, 1), roughness=0.1, emission=(1, 1, 1), emission_strength=0.4)

    # Torso
    torso = add_capsule_part(f"{prefix}_Torso", (0, 0, 0.92), 0.44, 1.32, 32, 17, scale=(1.0, 0.88, 1.0))
    for v in torso.data.vertices:
        zn = (v.co.z + 0.66) / 1.32
        taper = 1.0 - 0.11 * max(0.0, zn - 0.45)
        v.co.x *= taper
        v.co.y *= taper
    torso.data.materials.append(mat_body)

    # Clean raised waist belt ring (eliminates z-fighting seam!)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.415, minor_radius=0.048, location=(0, 0, 0.68))
    belt = bpy.context.active_object
    belt.name = f"{prefix}_Belt"
    belt.scale = (1.02, 0.91, 1.15)
    belt.data.materials.append(mat_belt)
    for p in belt.data.polygons:
        p.use_smooth = True

    # Pants lower cap (slightly wider than lower torso, tucked cleanly under belt)
    pants = add_capsule_part(f"{prefix}_Pants", (0, 0, 0.50), 0.452, 0.66, 28, 13, scale=(1.0, 0.89, 0.72))
    pants.data.materials.append(mat_pants)

    # Faceplate & eyes
    face = add_capsule_part(f"{prefix}_Face", (0, -0.34, 1.18), 0.22, 0.44, 24, 13, scale=(1.05, 0.42, 0.82))
    face.data.materials.append(mat_face)

    parts = [torso, belt, pants, face]
    for sx in (-0.09, 0.09):
        eye = add_capsule_part(f"{prefix}_Eye_{sx:.2f}", (sx, -0.43, 1.20), 0.04, 0.13, 14, 9, scale=(0.85, 0.55, 1.0))
        eye.data.materials.append(mat_eye)
        shine = add_capsule_part(f"{prefix}_Shine_{sx:.2f}", (sx + 0.015, -0.453, 1.23), 0.012, 0.024, 10, 7)
        shine.data.materials.append(mat_shine)
        parts.extend([eye, shine])

    # Legs & Feet
    for sx in (-0.18, 0.18):
        leg = add_capsule_part(f"{prefix}_Leg_{sx:.2f}", (sx, 0, 0.24), 0.12, 0.46, 18, 9)
        leg.data.materials.append(mat_pants)
        foot = add_capsule_part(f"{prefix}_Foot_{sx:.2f}", (sx, -0.05, 0.08), 0.11, 0.28, 18, 9, rotation=(math.radians(90), 0, 0))
        foot.data.materials.append(mat_body)
        parts.extend([leg, foot])

    # Arms & Hands
    ang = math.radians(126 if arm_up else arm_angle_deg)
    for sign in (-1.0, 1.0):
        arm_len = 0.46
        cx = sign * 0.41 + sign * math.sin(ang) * (arm_len * 0.42)
        cz = 0.96 - math.cos(ang) * (arm_len * 0.42)
        arm = add_capsule_part(f"{prefix}_Arm_{sign}", (cx, 0, cz), 0.10, arm_len, 18, 9, rotation=(0, -sign * ang, 0))
        arm.data.materials.append(mat_body)
        hx = sign * 0.41 + sign * math.sin(ang) * (arm_len * 0.86)
        hz = 0.96 - math.cos(ang) * (arm_len * 0.86)
        hand = add_capsule_part(f"{prefix}_Hand_{sign}", (hx, 0, hz), 0.114, 0.22, 16, 9)
        hand.data.materials.append(mat_belt)
        parts.extend([arm, hand])

    for p in parts:
        p.parent = root
    return root, parts


def add_astronaut_accessories(root):
    mat_glass = make_vinyl_material("Astro_Glass", (0.12, 0.78, 0.96), roughness=0.06, coat=0.95,
                                    emission=(0.1, 0.6, 0.9), emission_strength=0.2)
    mat_white = make_vinyl_material("Astro_White", (0.96, 0.97, 0.99), roughness=0.25, coat=0.5)
    mat_orange = make_vinyl_material("Astro_Orange", (1.0, 0.48, 0.10), roughness=0.28, coat=0.5)

    # Space bubble rim + glossy visor dome
    bpy.ops.mesh.primitive_torus_add(major_radius=0.26, minor_radius=0.04, location=(0, -0.27, 1.18), rotation=(math.radians(90), 0, 0))
    rim = bpy.context.active_object
    rim.scale = (1.05, 0.88, 1.0)
    rim.data.materials.append(mat_orange)
    for p in rim.data.polygons:
        p.use_smooth = True
    rim.parent = root

    visor = add_capsule_part("Astro_Visor", (0, -0.34, 1.18), 0.24, 0.44, 24, 13, scale=(1.06, 0.55, 0.85))
    visor.data.materials.append(mat_glass)
    visor.parent = root

    # Jetpack + twin thrusters
    pack = add_box("Astro_Pack", (0, 0.42, 0.95), (0.46, 0.26, 0.54), mat_white, bevel=0.06)
    pack.parent = root
    for sx in (-0.13, 0.13):
        nozzle = add_cone(f"Astro_Nozzle_{sx}", (sx, 0.42, 0.62), 0.09, 0.05, 0.18, mat_orange)
        nozzle.parent = root


def add_dino_accessories(root):
    mat_spike = make_vinyl_material("Dino_Spike", (1.0, 0.76, 0.08), roughness=0.26, coat=0.45)
    mat_green = make_vinyl_material("Dino_Green", (0.18, 0.84, 0.46), roughness=0.30, coat=0.4)
    # Dorsal spikes along top/back
    for idx, (y, z, rx) in enumerate([(-0.02, 1.62, -15), (0.20, 1.50, 28), (0.36, 1.24, 62), (0.42, 0.94, 85)]):
        sp = add_cone(f"Dino_Spike_{idx}", (0, y, z), 0.11, 0.01, 0.26, mat_spike, rot=(math.radians(rx), 0, 0))
        sp.parent = root
    # Cute stubby tail
    tail = add_cone("Dino_Tail", (0, 0.52, 0.46), 0.16, 0.03, 0.48, mat_green, rot=(math.radians(-68), 0, 0))
    tail.parent = root


def add_knight_accessories(root):
    mat_steel = make_vinyl_material("Knight_Steel", (0.76, 0.80, 0.86), roughness=0.18, coat=0.6)
    mat_plume = make_vinyl_material("Knight_Plume", (0.98, 0.16, 0.34), roughness=0.30, coat=0.4)
    mat_dark = make_vinyl_material("Knight_Visor", (0.10, 0.12, 0.16), roughness=0.20, coat=0.6)

    # Helmet brow & visor guard
    brow = add_box("Knight_Brow", (0, -0.35, 1.38), (0.50, 0.25, 0.11), mat_steel, bevel=0.03)
    brow.parent = root
    crest = add_box("Knight_Crest", (0, 0.02, 1.62), (0.12, 0.46, 0.18), mat_steel, bevel=0.04)
    crest.parent = root
    plume = add_capsule_part("Knight_Plume", (0, 0.12, 1.76), 0.11, 0.44, 18, 9, rotation=(math.radians(65), 0, 0))
    plume.data.materials.append(mat_plume)
    plume.parent = root
    slit = add_box("Knight_Slit", (0, -0.44, 1.20), (0.36, 0.05, 0.08), mat_dark, bevel=0.01)
    slit.parent = root


def add_pineapple_accessories(root):
    mat_leaf = make_vinyl_material("Pine_Leaf", (0.14, 0.80, 0.34), roughness=0.28, coat=0.4)
    mat_shade = make_vinyl_material("Pine_Shades", (0.06, 0.06, 0.09), roughness=0.08, coat=0.9)
    # Spiky green leaf crown
    for i in range(6):
        ang = i * (2 * math.pi / 6)
        lf = add_cone(f"Pine_Leaf_{i}", (0.12 * math.cos(ang), 0.12 * math.sin(ang), 1.68), 0.10, 0.01, 0.42, mat_leaf,
                      rot=(math.radians(28) * math.sin(ang), -math.radians(28) * math.cos(ang), 0))
        lf.parent = root
    top_lf = add_cone("Pine_Leaf_Top", (0, 0, 1.76), 0.11, 0.01, 0.50, mat_leaf)
    top_lf.parent = root
    # Cool sunglasses
    for sx in (-0.11, 0.11):
        lens = add_box(f"Pine_Lens_{sx}", (sx, -0.44, 1.20), (0.16, 0.06, 0.11), mat_shade, bevel=0.02)
        lens.parent = root
    bridge = add_box("Pine_Bridge", (0, -0.44, 1.22), (0.10, 0.04, 0.03), mat_shade, bevel=0.01)
    bridge.parent = root


def add_kitty_accessories(root):
    mat_pink = make_vinyl_material("Kitty_Pink", (1.0, 0.45, 0.78), roughness=0.28, coat=0.45)
    mat_inner = make_vinyl_material("Kitty_Inner", (1.0, 0.80, 0.90), roughness=0.30, coat=0.4)
    for side, sx in [("L", -0.22), ("R", 0.22)]:
        ear = add_cone(f"Kitty_Ear_{side}", (sx, 0.0, 1.62), 0.13, 0.02, 0.28, mat_pink,
                       rot=(0, -math.radians(18) * (1 if sx < 0 else -1), 0))
        ear.parent = root
        inner = add_cone(f"Kitty_Inner_{side}", (sx, -0.05, 1.61), 0.07, 0.01, 0.20, mat_inner,
                         rot=(0, -math.radians(18) * (1 if sx < 0 else -1), 0))
        inner.parent = root
    # Cute curled cat tail
    tail = add_capsule_part("Kitty_Tail", (0, 0.48, 0.64), 0.065, 0.55, 16, 9, rotation=(math.radians(-42), 0, 0))
    tail.data.materials.append(mat_pink)
    tail.parent = root


def add_ninja_accessories(root):
    mat_band = make_vinyl_material("Ninja_Headband", (0.06, 0.84, 0.96), roughness=0.25, coat=0.5,
                                   emission=(0.06, 0.84, 0.96), emission_strength=0.25)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.39, minor_radius=0.045, location=(0, -0.02, 1.38))
    hb = bpy.context.active_object
    hb.name = "Ninja_Band"
    hb.scale = (0.98, 0.88, 1.2)
    hb.data.materials.append(mat_band)
    for p in hb.data.polygons:
        p.use_smooth = True
    hb.parent = root
    # Flowing headband tails
    for side, rz in [("L", 22), ("R", -18)]:
        t = add_box(f"Ninja_Tail_{side}", (0.12 if side == "R" else -0.12, 0.44, 1.32), (0.08, 0.42, 0.04),
                    mat_band, rot=(math.radians(-22), 0, math.radians(rz)), bevel=0.01)
        t.parent = root


CHARACTER_SPECS = [
    ("bean_astronaut", (0.96, 0.97, 0.99), (0.90, 0.92, 0.96), (1.0, 0.48, 0.10), add_astronaut_accessories, False),
    ("bean_dino", (0.18, 0.84, 0.46), (0.58, 0.95, 0.64), (1.0, 0.76, 0.08), add_dino_accessories, True),
    ("bean_knight", (0.72, 0.76, 0.84), (0.16, 0.38, 0.92), (1.0, 0.80, 0.14), add_knight_accessories, False),
    ("bean_pineapple", (1.00, 0.78, 0.08), (0.96, 0.52, 0.08), (0.14, 0.80, 0.34), add_pineapple_accessories, True),
    ("bean_kitty", (1.00, 0.48, 0.80), (1.00, 0.86, 0.94), (0.98, 0.22, 0.56), add_kitty_accessories, False),
    ("bean_ninja", (0.14, 0.16, 0.28), (0.22, 0.24, 0.40), (0.06, 0.84, 0.96), add_ninja_accessories, True),
]


def export_individual_characters():
    for fname, body_col, pants_col, belt_col, acc_fn, arm_up in CHARACTER_SPECS:
        clear_scene()
        root, _ = create_base_bean(fname, body_col, pants_col, belt_col, arm_up=arm_up)
        acc_fn(root)
        blend_path = os.path.join(CHAR_DIR, f"{fname}.blend")
        glb_path = os.path.join(CHAR_DIR, f"{fname}.glb")
        bpy.ops.wm.save_as_mainfile(filepath=blend_path)
        bpy.ops.export_scene.gltf(filepath=glb_path, export_format='GLB')
        print(f"Saved {fname}.blend and {fname}.glb")


def render_lineup():
    clear_scene()
    scene = bpy.context.scene
    scene.view_settings.view_transform = 'Standard'

    world = bpy.data.worlds.new("CandyWorld")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs["Color"].default_value = (0.36, 0.78, 1.0, 1.0)
        bg.inputs["Strength"].default_value = 0.5

    sun_data = bpy.data.lights.new("SunKey", type='SUN')
    sun_data.energy = 3.6
    sun_obj = bpy.data.objects.new("SunKey", sun_data)
    bpy.context.collection.objects.link(sun_obj)
    sun_obj.rotation_euler = (math.radians(44), math.radians(18), math.radians(-30))

    fill_data = bpy.data.lights.new("FillLight", type='AREA')
    fill_data.energy = 280.0
    fill_data.size = 10.0
    fill_obj = bpy.data.objects.new("FillLight", fill_data)
    bpy.context.collection.objects.link(fill_obj)
    fill_obj.location = (-4.0, -7.0, 4.0)
    fill_obj.rotation_euler = (Vector((0, 0, 1.0)) - fill_obj.location).to_track_quat('-Z', 'Y').to_euler()

    # Glossy Candy Floor
    bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=12.0, depth=0.3, location=(0, 0, -0.15))
    floor = bpy.context.active_object
    floor.data.materials.append(make_vinyl_material("Floor_Candy", (0.98, 0.28, 0.62), roughness=0.25, coat=0.5))

    xs = [-4.25, -2.55, -0.85, 0.85, 2.55, 4.25]
    for idx, (fname, body_col, pants_col, belt_col, acc_fn, arm_up) in enumerate(CHARACTER_SPECS):
        root, _ = create_base_bean(fname, body_col, pants_col, belt_col, arm_up=arm_up)
        acc_fn(root)
        root.location = (xs[idx], -0.25 if idx in (2, 3) else 0.15, 0.0)
        root.rotation_euler = (0, 0, math.radians((2.5 - idx) * -6.0))

    cam_data = bpy.data.cameras.new("LineupCam")
    cam_data.lens = 38
    cam = bpy.data.objects.new("LineupCam", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = (0.0, -11.5, 2.7)
    cam.rotation_euler = (Vector((0, 0, 0.95)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    scene.camera = cam

    scene.render.engine = 'BLENDER_EEVEE'
    scene.render.resolution_x = 1600
    scene.render.resolution_y = 850
    scene.render.filepath = os.path.join(RENDER_DIR, "07_more_mini_characters.png")
    bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    export_individual_characters()
    render_lineup()
    print("Done creating 6 costumed mini characters!")
