"""
Rebuilds all 7 Fall Guys-style Bean Characters with clean joint-pivoted hierarchy:
- BodyPivot (torso, belt, pants, face, eyes, costume head/back accessories)
- LegL_Pivot / LegR_Pivot (origin at hip joint for crisp running/jumping/kicking)
- ArmL_Pivot / ArmR_Pivot (origin at shoulder joint for pumping/flailing/diving)

Exports directly to godot_project/assets/models/characters/*.glb (and assets/characters/*.glb).
"""

import math
import os
import sys
import bpy
import bmesh
from mathutils import Vector

WORKSPACE = "/Users/swastik/Documents/fall guys"
SCRIPTS_DIR = os.path.join(WORKSPACE, "scripts")
CHAR_DIR = os.path.join(WORKSPACE, "assets", "characters")
GODOT_CHAR_DIR = os.path.join(WORKSPACE, "godot_project", "assets", "models", "characters")
os.makedirs(CHAR_DIR, exist_ok=True)
os.makedirs(GODOT_CHAR_DIR, exist_ok=True)

sys.path.insert(0, SCRIPTS_DIR)
from build_bean_character import add_capsule_part, make_vinyl_material
from build_more_characters import (
    clear_scene,
    add_box,
    add_cone,
    add_astronaut_accessories,
    add_dino_accessories,
    add_knight_accessories,
    add_pineapple_accessories,
    add_kitty_accessories,
    add_ninja_accessories,
)


def make_pivot(name, location, parent=None):
    piv = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(piv)
    piv.location = location
    if parent:
        piv.parent = parent
    return piv


def create_pivoted_bean(prefix, body_col, pants_col, belt_col, face_col=(0.97, 0.84, 0.74)):
    root = make_pivot(f"{prefix}_Root", (0, 0, 0))
    body_piv = make_pivot("BodyPivot", (0, 0, 0), root)

    mat_body = make_vinyl_material(f"{prefix}_Body", body_col, roughness=0.30, coat=0.45)
    mat_pants = make_vinyl_material(f"{prefix}_Pants", pants_col, roughness=0.32, coat=0.35)
    mat_belt = make_vinyl_material(f"{prefix}_Belt", belt_col, roughness=0.25, coat=0.50)
    mat_face = make_vinyl_material(f"{prefix}_Face", face_col, roughness=0.26, coat=0.45)
    mat_eye = make_vinyl_material(f"{prefix}_Eye", (0.05, 0.05, 0.08), roughness=0.10, coat=0.80)
    mat_shine = make_vinyl_material(f"{prefix}_Shine", (1, 1, 1), roughness=0.1, emission=(1, 1, 1), emission_strength=0.4)

    # Torso
    torso = add_capsule_part(f"{prefix}_Torso", (0, 0, 0.92), 0.44, 1.32, 28, 15, scale=(1.0, 0.88, 1.0))
    for v in torso.data.vertices:
        zn = (v.co.z + 0.66) / 1.32
        taper = 1.0 - 0.11 * max(0.0, zn - 0.45)
        v.co.x *= taper
        v.co.y *= taper
    torso.data.materials.append(mat_body)
    torso.parent = body_piv

    # Belt ring
    bpy.ops.mesh.primitive_torus_add(major_radius=0.415, minor_radius=0.048, location=(0, 0, 0.68))
    belt = bpy.context.active_object
    belt.name = f"{prefix}_Belt"
    belt.scale = (1.02, 0.91, 1.15)
    belt.data.materials.append(mat_belt)
    for p in belt.data.polygons:
        p.use_smooth = True
    belt.parent = body_piv

    # Pants
    pants = add_capsule_part(f"{prefix}_Pants", (0, 0, 0.50), 0.452, 0.66, 26, 13, scale=(1.0, 0.89, 0.72))
    pants.data.materials.append(mat_pants)
    pants.parent = body_piv

    # Faceplate & Eyes
    face = add_capsule_part(f"{prefix}_Face", (0, -0.34, 1.18), 0.22, 0.44, 22, 13, scale=(1.05, 0.42, 0.82))
    face.data.materials.append(mat_face)
    face.parent = body_piv

    for sx in (-0.09, 0.09):
        eye = add_capsule_part(f"{prefix}_Eye_{sx:.2f}", (sx, -0.43, 1.20), 0.04, 0.13, 14, 9, scale=(0.85, 0.55, 1.0))
        eye.data.materials.append(mat_eye)
        eye.parent = body_piv
        shine = add_capsule_part(f"{prefix}_Shine_{sx:.2f}", (sx + 0.015, -0.453, 1.23), 0.012, 0.024, 10, 7)
        shine.data.materials.append(mat_shine)
        shine.parent = body_piv

    # Joint-pivoted Legs (origin at hip y=0.45)
    for side, sx in [("L", -0.18), ("R", 0.18)]:
        leg_piv = make_pivot(f"Leg{side}_Pivot", (sx, 0.0, 0.45), root)
        leg = add_capsule_part(f"{prefix}_Leg_{side}", (0.0, 0.0, -0.21), 0.12, 0.44, 18, 9)
        leg.data.materials.append(mat_pants)
        leg.parent = leg_piv
        foot = add_capsule_part(f"{prefix}_Foot_{side}", (0.0, -0.06, -0.37), 0.11, 0.28, 18, 9, rotation=(math.radians(90), 0, 0))
        foot.data.materials.append(mat_body)
        foot.parent = leg_piv

    # Joint-pivoted Arms (origin at shoulder (sign*0.40, 0, 0.98))
    rest_ang = math.radians(28)
    for side, sign in [("L", -1.0), ("R", 1.0)]:
        arm_piv = make_pivot(f"Arm{side}_Pivot", (sign * 0.40, 0.0, 0.98), root)
        arm_len = 0.46
        cx = sign * math.sin(rest_ang) * (arm_len * 0.42)
        cz = -math.cos(rest_ang) * (arm_len * 0.42)
        arm = add_capsule_part(f"{prefix}_Arm_{side}", (cx, 0.0, cz), 0.10, arm_len, 18, 9, rotation=(0, -sign * rest_ang, 0))
        arm.data.materials.append(mat_body)
        arm.parent = arm_piv

        hx = sign * math.sin(rest_ang) * (arm_len * 0.88)
        hz = -math.cos(rest_ang) * (arm_len * 0.88)
        hand = add_capsule_part(f"{prefix}_Hand_{side}", (hx, 0.0, hz), 0.114, 0.22, 16, 9)
        hand.data.materials.append(mat_belt)
        hand.parent = arm_piv

    return root, body_piv


def main():
    specs = [
        ("bean_character", (0.98, 0.18, 0.52), (1.0, 0.92, 0.96), (1.0, 0.82, 0.14), None),
        ("bean_astronaut", (0.96, 0.97, 0.99), (0.90, 0.92, 0.96), (1.0, 0.48, 0.10), add_astronaut_accessories),
        ("bean_dino", (0.18, 0.84, 0.46), (0.58, 0.95, 0.64), (1.0, 0.76, 0.08), add_dino_accessories),
        ("bean_knight", (0.72, 0.76, 0.84), (0.16, 0.38, 0.92), (1.0, 0.80, 0.14), add_knight_accessories),
        ("bean_pineapple", (1.00, 0.78, 0.08), (0.96, 0.52, 0.08), (0.14, 0.80, 0.34), add_pineapple_accessories),
        ("bean_kitty", (1.00, 0.48, 0.80), (1.00, 0.86, 0.94), (0.98, 0.22, 0.56), add_kitty_accessories),
        ("bean_ninja", (0.14, 0.16, 0.28), (0.22, 0.24, 0.40), (0.06, 0.84, 0.96), add_ninja_accessories),
    ]

    for fname, body_col, pants_col, belt_col, acc_fn in specs:
        clear_scene()
        root, body_piv = create_pivoted_bean(fname, body_col, pants_col, belt_col)
        if acc_fn is not None:
            acc_fn(body_piv)
        for out_dir in [CHAR_DIR, GODOT_CHAR_DIR]:
            glb_path = os.path.join(out_dir, f"{fname}.glb")
            bpy.ops.export_scene.gltf(filepath=glb_path, export_format='GLB')
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(CHAR_DIR, f"{fname}.blend"))
        print(f"Exported pivoted {fname}.glb")


if __name__ == "__main__":
    main()
