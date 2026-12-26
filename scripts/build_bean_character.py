"""
Builds a stylized Fall Guys-inspired rigged Bean Character in Blender 5.3,
exports .blend and .glb, and renders a multi-color character lineup preview.
"""

import math
import os
import bpy
import bmesh
from mathutils import Vector, Euler

WORKSPACE = "/Users/swastik/Documents/fall guys"
CHAR_DIR = os.path.join(WORKSPACE, "assets", "characters")
RENDER_DIR = os.path.join(WORKSPACE, "renders")
os.makedirs(CHAR_DIR, exist_ok=True)
os.makedirs(RENDER_DIR, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def make_vinyl_material(name, color, roughness=0.34, coat=0.35, emission=None, emission_strength=0.0):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    links = mat.node_tree.links
    bsdf = nodes.get("Principled BSDF")
    if bsdf is None:
        bsdf = nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.55
    if "Coat Weight" in bsdf.inputs:
        bsdf.inputs["Coat Weight"].default_value = coat
        bsdf.inputs["Coat Roughness"].default_value = 0.15
    if emission is not None and "Emission Color" in bsdf.inputs:
        bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
        bsdf.inputs["Emission Strength"].default_value = emission_strength
    return mat


def add_capsule_part(name, location, radius, depth, segments=24, rings=12, scale=(1, 1, 1), rotation=(0, 0, 0)):
    """Creates a clean manifold capsule/pill mesh."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    # Odd ring count ensures no equatorial zero-offset ambiguity
    bmesh.ops.create_uvsphere(bm, u_segments=segments, v_segments=rings | 1, radius=radius)
    half_cyl = max(0.0, (depth - 2.0 * radius) * 0.5)
    for v in bm.verts:
        if v.co.z >= 0.0:
            v.co.z += half_cyl
        else:
            v.co.z -= half_cyl
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    mesh.validate(verbose=False)

    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.location = location
    obj.scale = scale
    obj.rotation_euler = rotation
    for poly in obj.data.polygons:
        poly.use_smooth = True
    return obj


def build_bean_parts(prefix="Bean", body_color=(0.98, 0.25, 0.55), belly_color=(1.0, 0.72, 0.85),
                     face_color=(0.96, 0.82, 0.72), eye_color=(0.06, 0.06, 0.09),
                     with_crown=False, with_rig=True):
    """Builds a complete stylized bean character with optional rig and crown."""
    root_empty = bpy.data.objects.new(f"{prefix}_Root", None)
    bpy.context.collection.objects.link(root_empty)

    mat_body = make_vinyl_material(f"{prefix}_Mat_Body", body_color, roughness=0.32, coat=0.4)
    mat_belly = make_vinyl_material(f"{prefix}_Mat_Belly", belly_color, roughness=0.35, coat=0.3)
    mat_face = make_vinyl_material(f"{prefix}_Mat_Face", face_color, roughness=0.28, coat=0.45)
    mat_eye = make_vinyl_material(f"{prefix}_Mat_Eye", eye_color, roughness=0.12, coat=0.8)
    mat_highlight = make_vinyl_material(f"{prefix}_Mat_White", (1.0, 1.0, 1.0), roughness=0.1,
                                        emission=(1.0, 1.0, 1.0), emission_strength=0.4)

    # 1. Chunky Jellybean Torso (tapered slightly narrower at top, chubby middle)
    torso = add_capsule_part(
        f"{prefix}_Torso",
        location=(0.0, 0.0, 0.92),
        radius=0.46,
        depth=1.35,
        segments=32,
        rings=18,
        scale=(1.0, 0.88, 1.0),
    )
    # Taper top slightly for signature bean silhouette
    for v in torso.data.vertices:
        z_norm = (v.co.z + 0.675) / 1.35  # 0 bottom .. 1 top
        taper = 1.0 - 0.12 * max(0.0, z_norm - 0.45)
        v.co.x *= taper
        v.co.y *= taper
    torso.data.materials.append(mat_body)

    # Subtle lower-body pant/color band
    band = add_capsule_part(
        f"{prefix}_LowerBand",
        location=(0.0, 0.0, 0.62),
        radius=0.468,
        depth=0.96,
        segments=32,
        rings=14,
        scale=(1.0, 0.89, 0.62),
    )
    band.data.materials.append(mat_belly)

    # 2. Faceplate (smooth rounded oval embedded on front -Y face)
    face = add_capsule_part(
        f"{prefix}_Faceplate",
        location=(0.0, -0.355, 1.18),
        radius=0.23,
        depth=0.46,
        segments=28,
        rings=14,
        scale=(1.05, 0.42, 0.82),
    )
    face.data.materials.append(mat_face)

    # 3. Pill Eyes (left & right)
    eyes = []
    for side, sx in [("L", -0.095), ("R", 0.095)]:
        eye = add_capsule_part(
            f"{prefix}_Eye_{side}",
            location=(sx, -0.445, 1.20),
            radius=0.042,
            depth=0.14,
            segments=16,
            rings=10,
            scale=(0.85, 0.55, 1.0),
        )
        eye.data.materials.append(mat_eye)
        eyes.append(eye)

        # Tiny eye shine dot
        shine = add_capsule_part(
            f"{prefix}_EyeShine_{side}",
            location=(sx + 0.015, -0.468, 1.23),
            radius=0.013,
            depth=0.026,
            segments=10,
            rings=8,
        )
        shine.data.materials.append(mat_highlight)
        eyes.append(shine)

    # 4. Stubby Legs & Pill Feet
    legs = []
    for side, sx in [("L", -0.19), ("R", 0.19)]:
        leg = add_capsule_part(
            f"{prefix}_Leg_{side}",
            location=(sx, 0.0, 0.24),
            radius=0.125,
            depth=0.48,
            segments=20,
            rings=10,
        )
        leg.data.materials.append(mat_belly)
        legs.append(leg)

        foot = add_capsule_part(
            f"{prefix}_Foot_{side}",
            location=(sx, -0.05, 0.08),
            radius=0.115,
            depth=0.30,
            segments=20,
            rings=10,
            rotation=(math.radians(90), 0, 0),
        )
        foot.data.materials.append(mat_body)
        legs.append(foot)

    # 5. Noodle Arms & Attached Mitten Hands (aligned neatly along angled arm axis)
    arms = []
    arm_angle = math.radians(32)
    for side, sign in [("L", -1.0), ("R", 1.0)]:
        # Shoulder pivot around (sign*0.42, 0, 0.96), extending outward & slightly down
        arm_len = 0.48
        cx = sign * 0.42 + sign * math.sin(arm_angle) * (arm_len * 0.42)
        cz = 0.96 - math.cos(arm_angle) * (arm_len * 0.42)
        arm = add_capsule_part(
            f"{prefix}_Arm_{side}",
            location=(cx, 0.0, cz),
            radius=0.105,
            depth=arm_len,
            segments=20,
            rings=11,
            rotation=(0.0, -sign * arm_angle, 0.0),
        )
        arm.data.materials.append(mat_body)
        arms.append(arm)

        hx = sign * 0.42 + sign * math.sin(arm_angle) * (arm_len * 0.86)
        hz = 0.96 - math.cos(arm_angle) * (arm_len * 0.86)
        hand = add_capsule_part(
            f"{prefix}_Hand_{side}",
            location=(hx, -0.01, hz),
            radius=0.118,
            depth=0.24,
            segments=18,
            rings=11,
        )
        hand.data.materials.append(mat_belly)
        arms.append(hand)

    parts = [torso, band, face] + eyes + legs + arms

    # Optional Golden Crown accessory
    if with_crown:
        mat_gold = make_vinyl_material(f"{prefix}_Mat_Gold", (1.0, 0.78, 0.12), roughness=0.18, coat=0.7,
                                       emission=(1.0, 0.75, 0.1), emission_strength=0.15)
        bm = bmesh.new()
        bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=16,
                              radius1=0.22, radius2=0.27, depth=0.22)
        crown_mesh = bpy.data.meshes.new(f"{prefix}_Crown")
        bm.to_mesh(crown_mesh)
        bm.free()
        crown = bpy.data.objects.new(f"{prefix}_Crown", crown_mesh)
        bpy.context.collection.objects.link(crown)
        crown.location = (0.0, 0.0, 1.66)
        crown.data.materials.append(mat_gold)
        for p in crown.data.polygons:
            p.use_smooth = True
        parts.append(crown)

        # Crown jewels/points
        for i in range(5):
            ang = i * (2 * math.pi / 5)
            pt = add_capsule_part(
                f"{prefix}_CrownTip_{i}",
                location=(0.24 * math.cos(ang), 0.24 * math.sin(ang), 1.80),
                radius=0.045,
                depth=0.09,
                segments=12,
                rings=8,
            )
            pt.data.materials.append(mat_gold)
            parts.append(pt)

    if with_rig:
        arm_data = bpy.data.armatures.new(f"{prefix}_Armature")
        arm_obj = bpy.data.objects.new(f"{prefix}_Rig", arm_data)
        bpy.context.collection.objects.link(arm_obj)
        arm_obj.parent = root_empty

        bpy.context.view_layer.objects.active = arm_obj
        bpy.ops.object.mode_set(mode='EDIT')
        eb = arm_data.edit_bones

        def add_bone(bname, head, tail, parent=None):
            b = eb.new(bname)
            b.head = head
            b.tail = tail
            if parent:
                b.parent = parent
            return b

        pelvis = add_bone("Pelvis", (0, 0, 0.45), (0, 0, 0.75))
        spine = add_bone("Spine", (0, 0, 0.75), (0, 0, 1.10), pelvis)
        head = add_bone("Head", (0, 0, 1.10), (0, 0, 1.55), spine)

        for side, sign in [("L", -1.0), ("R", 1.0)]:
            sh = add_bone(f"Shoulder_{side}", (sign * 0.34, 0, 0.98), (sign * 0.44, 0, 0.94), spine)
            uarm = add_bone(f"UpperArm_{side}", (sign * 0.44, 0, 0.94), (sign * 0.58, 0, 0.72), sh)
            add_bone(f"Hand_{side}", (sign * 0.58, 0, 0.72), (sign * 0.65, 0, 0.58), uarm)

            hip = add_bone(f"Hip_{side}", (sign * 0.19, 0, 0.45), (sign * 0.19, 0, 0.24), pelvis)
            add_bone(f"Foot_{side}", (sign * 0.19, 0, 0.24), (sign * 0.19, -0.14, 0.05), hip)

        bpy.ops.object.mode_set(mode='OBJECT')

        # Join body meshes into one clean multi-material character mesh for export & smooth rigging
        bpy.ops.object.select_all(action='DESELECT')
        for p in parts:
            p.select_set(True)
        bpy.context.view_layer.objects.active = torso
        bpy.ops.object.join()
        char_mesh_obj = bpy.context.view_layer.objects.active
        char_mesh_obj.name = f"{prefix}_Mesh"

        # Parent to armature with automatic weights
        bpy.ops.object.select_all(action='DESELECT')
        char_mesh_obj.select_set(True)
        arm_obj.select_set(True)
        bpy.context.view_layer.objects.active = arm_obj
        bpy.ops.object.parent_set(type='ARMATURE_AUTO')

        return root_empty, arm_obj, char_mesh_obj
    else:
        for p in parts:
            p.parent = root_empty
        return root_empty, None, parts


def setup_studio_environment():
    # World sky gradient
    world = bpy.data.worlds.new("CandyWorld")
    bpy.context.scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs["Color"].default_value = (0.35, 0.78, 1.0, 1.0)
        bg.inputs["Strength"].default_value = 0.45

    # Sun key light
    sun_data = bpy.data.lights.new(name="SunKey", type='SUN')
    sun_data.energy = 3.8
    sun_data.angle = math.radians(6)
    sun_obj = bpy.data.objects.new(name="SunKey", object_data=sun_data)
    bpy.context.collection.objects.link(sun_obj)
    sun_obj.rotation_euler = (math.radians(44), math.radians(18), math.radians(-30))

    # Warm fill light
    fill_data = bpy.data.lights.new(name="FillLight", type='AREA')
    fill_data.energy = 260.0
    fill_data.size = 7.0
    fill_data.color = (1.0, 0.94, 0.98)
    fill_obj = bpy.data.objects.new(name="FillLight", object_data=fill_data)
    bpy.context.collection.objects.link(fill_obj)
    fill_obj.location = (-4.5, -6.0, 3.8)
    direction = Vector((0, 0, 1.0)) - fill_obj.location
    fill_obj.rotation_euler = direction.to_track_quat('-Z', 'Y').to_euler()


def main():
    # 1. Build clean standalone rigged Bean Character (.blend + .glb)
    clear_scene()
    root, arm, mesh_obj = build_bean_parts(
        prefix="FallBean",
        body_color=(0.98, 0.24, 0.54),
        belly_color=(1.0, 0.80, 0.88),
        face_color=(0.97, 0.84, 0.74),
        with_crown=False,
        with_rig=True,
    )
    blend_path = os.path.join(CHAR_DIR, "bean_character.blend")
    glb_path = os.path.join(CHAR_DIR, "bean_character.glb")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    bpy.ops.export_scene.gltf(filepath=glb_path, export_format='GLB')
    print(f"Exported rigged bean to {blend_path} and {glb_path}")

    # 2. Build 4-variant showcase scene and render high-res preview
    clear_scene()
    setup_studio_environment()

    # Glossy studio floor disc
    bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=8.5, depth=0.25, location=(0, 0, -0.125))
    floor = bpy.context.active_object
    floor.data.materials.append(make_vinyl_material("Floor_Mat", (0.14, 0.56, 0.88), roughness=0.26, coat=0.45))

    variants = [
        ("Bean_Pink", (-2.6, 0.1, 0.0), (0, 0, math.radians(15)), (0.98, 0.14, 0.48), (1.0, 0.92, 0.96), (0.97, 0.84, 0.74), False),
        ("Bean_Cyan", (-0.88, -0.2, 0.0), (0, 0, math.radians(6)), (0.05, 0.78, 0.92), (1.0, 0.88, 0.12), (0.98, 0.88, 0.78), False),
        ("Bean_Crown", (0.88, -0.2, 0.0), (0, 0, math.radians(-6)), (0.52, 0.18, 0.96), (1.0, 0.78, 0.10), (0.96, 0.84, 0.74), True),
        ("Bean_Sunny", (2.6, 0.1, 0.0), (0, 0, math.radians(-15)), (1.0, 0.72, 0.04), (0.98, 0.22, 0.45), (0.98, 0.87, 0.78), False),
    ]

    for name, loc, rot, c1, c2, fc, crown in variants:
        r, arm_obj, _ = build_bean_parts(
            prefix=name, body_color=c1, belly_color=c2, face_color=fc, with_crown=crown, with_rig=True
        )
        r.location = loc
        r.rotation_euler = rot
        # Give each bean a cute energetic pose in Pose Mode
        bpy.context.view_layer.objects.active = arm_obj
        bpy.ops.object.mode_set(mode='POSE')
        pb = arm_obj.pose.bones
        pb["Shoulder_L"].rotation_mode = 'XYZ'
        pb["Shoulder_R"].rotation_mode = 'XYZ'
        pb["UpperArm_L"].rotation_mode = 'XYZ'
        pb["UpperArm_R"].rotation_mode = 'XYZ'
        pb["Head"].rotation_mode = 'XYZ'
        pb["Hip_L"].rotation_mode = 'XYZ'
        if name == "Bean_Crown":
            pb["Shoulder_L"].rotation_euler = Euler((0, math.radians(-35), 0))
            pb["Shoulder_R"].rotation_euler = Euler((0, math.radians(35), 0))
            pb["Head"].rotation_euler = Euler((math.radians(-6), 0, 0))
        elif name == "Bean_Cyan":
            pb["Shoulder_R"].rotation_euler = Euler((0, math.radians(40), math.radians(15)))
            pb["Hip_L"].rotation_euler = Euler((math.radians(-15), 0, 0))
        elif name == "Bean_Sunny":
            pb["Shoulder_L"].rotation_euler = Euler((0, math.radians(-25), 0))
            pb["Shoulder_R"].rotation_euler = Euler((0, math.radians(18), 0))
        else:
            pb["Shoulder_R"].rotation_euler = Euler((0, math.radians(42), 0))
            pb["Head"].rotation_euler = Euler((0, 0, math.radians(-8)))
        bpy.ops.object.mode_set(mode='OBJECT')

    # Camera
    cam_data = bpy.data.cameras.new("ShowcaseCam")
    cam_data.lens = 38
    cam_obj = bpy.data.objects.new("ShowcaseCam", cam_data)
    bpy.context.collection.objects.link(cam_obj)
    cam_obj.location = (0.0, -8.5, 2.3)
    direction = Vector((0.0, 0.0, 0.92)) - cam_obj.location
    cam_obj.rotation_euler = direction.to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam_obj

    scene = bpy.context.scene
    scene.view_settings.view_transform = 'Standard'
    scene.render.engine = 'BLENDER_EEVEE'
    scene.render.resolution_x = 1400
    scene.render.resolution_y = 800
    scene.render.filepath = os.path.join(RENDER_DIR, "01_bean_characters_showcase.png")
    bpy.ops.render.render(write_still=True)
    print("Rendered 01_bean_characters_showcase.png")


if __name__ == "__main__":
    main()
