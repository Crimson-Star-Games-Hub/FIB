"""Munta el gos mutant del clavegueram (GLB de Tripo + animacions de Blender).

Importa el GLB rigat de Tripo (`dog_mutant_raw.glb`), li posa el material PBR
amb les textures optimitzades d'`opt_textures/` i hi crea les accions
`Idle`, `Walk`, `Run`, `Attack`, `Hit` i `Death` sobre l'esquelet quadrúpede.
Exporta un GLB autocontingut a `../creatures/dog_mutant.glb`.

Ús:
  blender -b --python build_dog.py
  FIB_DOG_RAW=<raw.glb> blender -b --python build_dog.py
"""
import math
import os
import sys

import bpy
from mathutils import Quaternion, Vector

SOURCE_DIR = os.path.dirname(os.path.abspath(__file__))
OUT_DIR = os.path.normpath(os.path.join(SOURCE_DIR, "..", "creatures"))
TEX_DIR = os.path.join(SOURCE_DIR, "opt_textures")
RAW_PATH = os.environ.get("FIB_DOG_RAW", os.path.join(SOURCE_DIR, "dog_mutant_raw.glb"))
OUT_PATH = os.path.join(OUT_DIR, "dog_mutant.glb")
FPS = 30

# Noms d'ossos de l'esquelet quadrúpede de Tripo.
ROOT = "tripo::Root"
SPINE = ["tripo::Spine_1", "tripo::Spine_2", "tripo::Spine_3"]
TAIL = ["tripo::Tail_0", "tripo::Tail_1", "tripo::Tail_2", "tripo::Tail_3"]
HEAD = ["tripo::Head_0", "tripo::Head_1", "tripo::Head_2"]
EARS = ["bone_12", "tripo::Head_3"]
JAW = "bone_14"
# (os de l'espatlla/cadera opcional, cadena de la pota de dalt a baix)
FRONT_L = ("tripo::Spine_4", ["tripo::0_Right_Limb_0", "tripo::0_Right_Limb_1",
                              "tripo::0_Right_Limb_2", "tripo::0_Right_Limb_3"])
FRONT_R = ("bone_20", ["bone_21", "bone_22", "bone_23", "bone_24"])
REAR_L = (None, ["tripo::0_Left_Limb_0", "tripo::0_Left_Limb_1",
                 "tripo::0_Left_Limb_2", "tripo::0_Left_Limb_3"])
REAR_R = (None, ["tripo::1_Right_Limb_0", "tripo::1_Right_Limb_1",
                 "tripo::1_Right_Limb_2", "tripo::1_Right_Limb_3"])
LEGS = [("fl", FRONT_L, True), ("fr", FRONT_R, True), ("rl", REAR_L, False), ("rr", REAR_R, False)]
CONTROLLED = ([ROOT] + SPINE + TAIL + HEAD + EARS + [JAW]
              + [b for _k, (top, chain), _f in LEGS for b in ([top] if top else []) + chain])


def qx(a):
    return Quaternion((1.0, 0.0, 0.0), a)


def qy(a):
    return Quaternion((0.0, 1.0, 0.0), a)


def qz(a):
    return Quaternion((0.0, 0.0, 1.0), a)


def set_rot(rig, bone_name, q_arm):
    pb = rig.pose.bones[bone_name]
    qr = pb.bone.matrix_local.to_quaternion()
    pb.rotation_mode = "QUATERNION"
    pb.rotation_quaternion = (qr.inverted() @ q_arm @ qr).normalized()


def set_loc(rig, bone_name, v_arm):
    pb = rig.pose.bones[bone_name]
    qr = pb.bone.matrix_local.to_quaternion()
    pb.location = qr.inverted() @ Vector(v_arm)


def reset_pose(rig):
    for name in CONTROLLED:
        pb = rig.pose.bones.get(name)
        if pb is None:
            continue
        pb.rotation_mode = "QUATERNION"
        pb.rotation_quaternion = (1.0, 0.0, 0.0, 0.0)
        pb.location = (0.0, 0.0, 0.0)
        pb.scale = (1.0, 1.0, 1.0)


def smooth(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3.0 - 2.0 * t)


def track(t, keys):
    """Interpola una corba de claus [(t, valor), ...] amb suavitzat."""
    if t <= keys[0][0]:
        return keys[0][1]
    for i in range(len(keys) - 1):
        t0, v0 = keys[i]
        t1, v1 = keys[i + 1]
        if t <= t1:
            u = smooth((t - t0) / max(t1 - t0, 1e-6))
            return v0 + (v1 - v0) * u
    return keys[-1][1]


def _set_leg(rig, leg, upper, lower, hock, paw, shoulder=0.0):
    _name, (top, chain), _front = leg
    if top:
        set_rot(rig, top, qy(shoulder))
    set_rot(rig, chain[0], qy(upper))
    set_rot(rig, chain[1], qy(lower))
    set_rot(rig, chain[2], qy(hock))
    set_rot(rig, chain[3], qy(paw))


def pose_gait(rig, ph, amp=1.0):
    """Trot quadrúpede en diagonal (FL+RR contra FR+RL)."""
    reset_pose(rig)
    # Dos suports per cicle: el cos puja i baixa suaument.
    set_loc(rig, ROOT, (0.0, 0.018 * amp * math.sin(ph + 0.4), 0.024 * amp * math.sin(2.0 * ph + 0.4)))
    set_rot(rig, ROOT, qy(0.045 * amp) @ qx(0.035 * amp * math.sin(ph)) @ qz(0.025 * amp * math.sin(ph)))
    for i, name in enumerate(SPINE):
        set_rot(rig, name, qy(0.025 * amp * math.sin(2.0 * ph - i * 0.4))
                @ qz(0.045 * amp * math.sin(ph + i * 0.35)))
    for leg, phase in [(LEGS[0], 0.0), (LEGS[1], math.pi),
                       (LEGS[2], math.pi), (LEGS[3], 0.0)]:
        p = ph + phase
        front = leg[2]
        swing = math.cos(p)
        lift = max(0.0, math.sin(p))
        if front:
            shoulder = -0.16 * amp * swing
            upper = -0.46 * amp * swing - 0.06 * amp
            lower = 0.14 * amp + 0.72 * amp * (lift ** 1.15)
            hock = 0.06 * amp + 0.30 * amp * lift
            paw = -0.08 * amp - 0.28 * amp * lift
        else:
            shoulder = 0.0
            upper = -0.42 * amp * swing + 0.08 * amp
            lower = 0.12 * amp + 0.58 * amp * (lift ** 1.15)
            hock = 0.05 * amp + 0.42 * amp * lift
            paw = -0.08 * amp - 0.30 * amp * lift
        _set_leg(rig, leg, upper, lower, hock, paw, shoulder)
    # Cap i coll compensen el balanceig i miren endavant.
    set_rot(rig, HEAD[0], qy(-0.06 * amp * math.sin(2.0 * ph + 0.4)) @ qz(0.035 * amp * math.sin(ph)))
    set_rot(rig, HEAD[1], qy(0.025 * amp * math.sin(2.0 * ph)) @ qz(-0.025 * amp * math.sin(ph)))
    set_rot(rig, HEAD[2], qy(0.03 * amp * math.sin(2.0 * ph + 1.0)))
    for i, name in enumerate(EARS):
        set_rot(rig, name, qy(-0.10 * amp * math.sin(2.0 * ph + i * 0.5)))
    set_rot(rig, JAW, qy(0.10 + 0.045 * amp * math.sin(2.0 * ph)))
    # Cua alçada que fueteja suaument enrere.
    for i, name in enumerate(TAIL):
        set_rot(rig, name, qy(0.13 * amp - 0.04 * i * amp * math.sin(2.0 * ph))
                @ qz(0.17 * amp * math.sin(ph - i * 0.55)))


def pose_idle(rig, t):
    w = 2.0 * math.pi * t / 3.0
    breathe = math.sin(w)
    sway = math.sin(w + 0.7)
    reset_pose(rig)
    set_loc(rig, ROOT, (0.012 * math.sin(w + 1.2), 0.008 * sway, 0.008 * breathe - 0.002))
    set_rot(rig, ROOT, qx(0.014 * sway) @ qz(0.018 * math.sin(w + 0.4)))
    for i, name in enumerate(SPINE):
        set_rot(rig, name, qy(0.022 * breathe * (1.0 if i == 1 else 0.55))
                @ qz(0.018 * math.sin(w + 0.4 + i * 0.3)))
    set_rot(rig, HEAD[0], qy(-0.025 * breathe) @ qz(0.10 * math.sin(w + 0.8)))
    set_rot(rig, HEAD[1], qy(0.02 * math.sin(w + 1.1)) @ qz(0.05 * math.sin(w + 0.8)))
    set_rot(rig, HEAD[2], qy(0.025 * math.sin(w + 1.8)) @ qx(0.03 * sway))
    # Orella esquerra amb una petita espenta periòdica.
    twitch = max(0.0, math.sin(2.0 * w - 0.6)) ** 8
    set_rot(rig, EARS[0], qy(-0.04 - 0.20 * twitch))
    set_rot(rig, EARS[1], qy(0.05 * source_twitch(w)))
    set_rot(rig, JAW, qy(0.10 + 0.04 * breathe))
    for i, name in enumerate(TAIL):
        set_rot(rig, name, qy(0.10 - 0.03 * breathe) @ qz(0.16 * math.sin(2.0 * w - i * 0.55)))
    # Potes gairebé quietes amb lleuger desplaçament del pes.
    for leg in LEGS:
        front = leg[2]
        _set_leg(rig, leg, -0.02, 0.08 if front else 0.07, 0.02, -0.03,
                 -0.02 * sway if front else 0.0)


def source_twitch(w):
    return 0.15 * math.sin(w + 2.0)


def pose_attack(rig, t):
    d = 0.80
    reset_pose(rig)
    rx = track(t, [(0.0, 0.0), (0.14, -0.075), (0.28, 0.36), (0.36, 0.43), (0.52, 0.18), (d, 0.0)])
    rz = track(t, [(0.0, 0.0), (0.14, -0.045), (0.30, 0.055), (0.42, 0.015), (0.55, 0.0), (d, 0.0)])
    pitch = track(t, [(0.0, 0.0), (0.14, -0.12), (0.30, 0.08), (0.42, 0.03), (d, 0.0)])
    roll = track(t, [(0.0, 0.0), (0.14, 0.05), (0.30, -0.04), (0.42, 0.02), (d, 0.0)])
    yaw = track(t, [(0.0, 0.0), (0.14, 0.12), (0.30, -0.10), (0.42, 0.04), (d, 0.0)])
    set_loc(rig, ROOT, (rx, 0.0, rz))
    set_rot(rig, ROOT, qy(pitch) @ qx(roll) @ qz(yaw))
    crouch = track(t, [(0.0, 0.0), (0.14, 1.0), (0.30, -0.4), (0.42, 0.2), (d, 0.0)])
    for i, name in enumerate(SPINE):
        set_rot(rig, name, qy(0.06 * crouch) @ qz(-0.05 * yaw * (i + 1) * 0.5))
    head_pitch = track(t, [(0.0, 0.0), (0.14, -0.22), (0.30, 0.22), (0.42, 0.15), (0.55, 0.02), (d, 0.0)])
    head_yaw = track(t, [(0.0, 0.0), (0.14, -0.12), (0.32, 0.10), (0.44, -0.14), (0.56, 0.08), (d, 0.0)])
    set_rot(rig, HEAD[0], qy(head_pitch * 0.5) @ qz(head_yaw * 0.5))
    set_rot(rig, HEAD[1], qy(head_pitch * 0.35) @ qz(head_yaw * 0.3))
    set_rot(rig, HEAD[2], qy(head_pitch * 0.45) @ qx(head_yaw * 0.5))
    ear = track(t, [(0.0, 0.0), (0.14, 1.0), (0.42, 0.8), (0.6, 0.0), (d, 0.0)])
    set_rot(rig, EARS[0], qy(-0.55 * ear))
    set_rot(rig, EARS[1], qy(-0.48 * ear))
    jaw = track(t, [(0.0, 0.08), (0.14, 0.18), (0.27, 0.52), (0.35, 0.50), (0.40, 0.05), (0.48, 0.12), (d, 0.08)])
    set_rot(rig, JAW, qy(jaw))
    front_up = track(t, [(0.0, -0.02), (0.14, 0.25), (0.29, -0.88), (0.38, -0.78), (0.55, -0.12), (d, -0.02)])
    front_lo = track(t, [(0.0, 0.10), (0.14, 0.55), (0.29, 0.20), (0.38, 0.34), (0.55, 0.16), (d, 0.10)])
    rear_up = track(t, [(0.0, 0.05), (0.14, 0.28), (0.30, 0.48), (0.42, 0.42), (0.58, 0.10), (d, 0.05)])
    rear_lo = track(t, [(0.0, 0.08), (0.14, 0.30), (0.30, 0.16), (0.42, 0.22), (0.58, 0.10), (d, 0.08)])
    _set_leg(rig, LEGS[0], front_up, front_lo, 0.18, -0.15, -0.16 * crouch)
    _set_leg(rig, LEGS[1], front_up * 0.92, front_lo * 0.94, 0.16, -0.13, -0.15 * crouch)
    _set_leg(rig, LEGS[2], rear_up, rear_lo, 0.22, -0.12)
    _set_leg(rig, LEGS[3], rear_up * 0.95, rear_lo * 0.92, 0.20, -0.10)
    tail_lash = track(t, [(0.0, 0.0), (0.15, 0.5), (0.32, -0.7), (0.45, 0.5), (0.6, 0.0), (d, 0.0)])
    for i, name in enumerate(TAIL):
        set_rot(rig, name, qy(0.16 * ear) @ qz(0.20 * tail_lash * (0.75 + 0.1 * i)))


def pose_hit(rig, t):
    d = 13.0 / FPS
    reset_pose(rig)
    fl = track(t, [(0.0, 0.0), (0.07, 1.0), (0.16, 0.55), (0.26, -0.16), (0.36, 0.06), (d, 0.0)])
    set_loc(rig, ROOT, (-0.10 * fl, 0.075 * fl, 0.035 * fl))
    set_rot(rig, ROOT, qx(0.27 * fl) @ qz(-0.16 * fl) @ qy(0.06 * fl))
    for i, name in enumerate(SPINE):
        set_rot(rig, name, qx(0.10 * fl * (i + 1) * 0.5) @ qz(0.09 * fl * (i + 1) * 0.5))
    head = track(t, [(0.0, 0.0), (0.07, 1.0), (0.18, 0.45), (0.30, -0.10), (d, 0.0)])
    set_rot(rig, HEAD[0], qy(0.24 * head) @ qx(0.28 * head))
    set_rot(rig, HEAD[1], qy(0.16 * head) @ qx(0.18 * head))
    set_rot(rig, HEAD[2], qy(0.18 * head) @ qz(0.16 * head))
    set_rot(rig, EARS[0], qy(-0.62 * max(0.0, fl)))
    set_rot(rig, EARS[1], qy(-0.55 * max(0.0, fl)))
    set_rot(rig, JAW, qy(0.10 + 0.26 * max(0.0, fl)))
    # Aixeca una pota davantera i arronsa el cos.
    _set_leg(rig, LEGS[0], 0.10 * fl - 0.32 * max(0.0, fl), 0.10 + 0.55 * max(0.0, fl), 0.16, -0.2, -0.10 * fl)
    _set_leg(rig, LEGS[1], 0.05 * fl, 0.10 + 0.25 * max(0.0, fl), 0.10, -0.10)
    _set_leg(rig, LEGS[2], 0.22 * fl, 0.16 + 0.22 * max(0.0, fl), 0.12, -0.08)
    _set_leg(rig, LEGS[3], 0.18 * fl, 0.14 + 0.16 * max(0.0, fl), 0.10, -0.08)
    for i, name in enumerate(TAIL):
        set_rot(rig, name, qy(-0.22 * max(0.0, fl)) @ qz(0.16 * fl * (0.7 + 0.1 * i)))


def pose_death(rig, t):
    d = 1.20
    reset_pose(rig)
    # Fases: tambaleig, potes que cedeixen i caiguda de costat fins a quedar quiet.
    fall = track(t, [(0.0, 0.0), (0.12, 0.18), (0.30, 0.52), (0.55, 1.0), (0.72, 1.05), (0.90, 1.0), (d, 1.0)])
    collapse = track(t, [(0.0, 0.0), (0.12, 0.12), (0.30, 0.40), (0.55, 0.88), (0.72, 1.0), (0.90, 1.0), (d, 1.0)])
    rx = track(t, [(0.0, 0.0), (0.14, -0.10), (0.34, -0.16), (0.60, -0.10), (d, -0.10)])
    rz = track(t, [(0.0, 0.0), (0.14, 0.01), (0.34, -0.04), (0.55, 0.09), (0.72, 0.165), (0.90, 0.155), (d, 0.155)])
    ry = track(t, [(0.0, 0.0), (0.34, 0.02), (0.58, -0.02), (d, -0.02)])
    set_loc(rig, ROOT, (rx, ry, rz))
    set_rot(rig, ROOT, qx(1.46 * collapse) @ qy(0.06 * fall) @ qz(-0.10 * fall))
    whimper = track(t, [(0.0, 0.0), (0.10, 1.0), (0.28, 0.7), (0.5, 0.2), (d, 0.0)])
    for i, name in enumerate(SPINE):
        set_rot(rig, name, qy(-0.10 * whimper - 0.05 * collapse) @ qx(0.05 * collapse * (i + 1) * 0.4))
    head = track(t, [(0.0, 0.0), (0.10, -0.28), (0.32, -0.12), (0.55, 0.20), (0.75, 0.36), (0.95, 0.32), (d, 0.32)])
    set_rot(rig, HEAD[0], qy(head * 0.6) @ qx(0.25 * collapse))
    set_rot(rig, HEAD[1], qy(head * 0.45) @ qx(0.16 * collapse))
    set_rot(rig, HEAD[2], qy(head * 0.45) @ qx(0.22 * collapse))
    set_rot(rig, EARS[0], qy(-0.50 * max(0.0, collapse)))
    set_rot(rig, EARS[1], qy(-0.42 * max(0.0, collapse)))
    set_rot(rig, JAW, qy(track(t, [(0.0, 0.08), (0.10, 0.34), (0.35, 0.25), (0.65, 0.30), (d, 0.28)])))
    # Potes doblegades; al final queden estirades i flàccides sobre el terra.
    buckle = track(t, [(0.0, 0.0), (0.12, 0.20), (0.32, 0.75), (0.55, 1.0), (0.72, 0.82), (0.92, 0.90), (d, 0.90)])
    limp = track(t, [(0.0, 0.0), (0.55, 0.0), (0.80, 1.0), (d, 1.0)])
    for li, leg in enumerate(LEGS):
        front = leg[2]
        side = 1.0 if leg[0] in ("fl", "rl") else -1.0
        up = (0.26 if front else 0.22) * buckle + 0.10 * limp * side
        lo = (0.52 if front else 0.46) * buckle + 0.15 * limp
        hock = 0.22 * buckle + 0.10 * limp
        paw = -0.16 * buckle
        _set_leg(rig, leg, up, lo, hock, paw,
                 (-0.14 * buckle if front else 0.0))
    for i, name in enumerate(TAIL):
        set_rot(rig, name, qy((0.10 - 0.08 * i) * collapse * 0.5)
                @ qz(0.10 * math.sin(0.8 * t + i * 0.4) * whimper))


ACTIONS = [
    ("Idle", 3.0, 90, lambda rig, f, n: pose_idle(rig, 3.0 * (f - 1) / n)),
    ("Walk", 1.0, 30, lambda rig, f, n: pose_gait(rig, 2.0 * math.pi * (f - 1) / n, 0.72)),
    ("Run", 16.0 / FPS, 16, lambda rig, f, n: pose_gait(rig, 2.0 * math.pi * (f - 1) / n, 1.15)),
    ("Attack", 24.0 / FPS, 24, lambda rig, f, n: pose_attack(rig, (24.0 / FPS) * (f - 1) / n)),
    ("Hit", 13.0 / FPS, 13, lambda rig, f, n: pose_hit(rig, (13.0 / FPS) * (f - 1) / n)),
    ("Death", 36.0 / FPS, 36, lambda rig, f, n: pose_death(rig, (36.0 / FPS) * (f - 1) / n)),
]


def make_material():
    mat = bpy.data.materials.new("CH_DogMutant")
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (1.0, 1.0, 1.0, 1.0)
    bsdf.inputs["Metallic"].default_value = 0.0
    bsdf.inputs["Roughness"].default_value = 0.82
    try:
        bsdf.inputs["Specular IOR Level"].default_value = 0.32
    except Exception:
        pass

    def tex_node(fn, non_color=False):
        img = bpy.data.images.load(os.path.join(TEX_DIR, fn), check_existing=False)
        if non_color:
            img.colorspace_settings.name = "Non-Color"
        n = nt.nodes.new("ShaderNodeTexImage")
        n.image = img
        n.interpolation = "Linear"
        return n

    diff = tex_node("dog_mutant_diff.jpg")
    nt.links.new(diff.outputs["Color"], bsdf.inputs["Base Color"])
    nrm_tex = tex_node("dog_mutant_norm.jpg", True)
    nmap = nt.nodes.new("ShaderNodeNormalMap")
    nmap.inputs["Strength"].default_value = 1.0
    nt.links.new(nrm_tex.outputs["Color"], nmap.inputs["Color"])
    nt.links.new(nmap.outputs["Normal"], bsdf.inputs["Normal"])
    rough = tex_node("dog_mutant_rough.jpg", True)
    nt.links.new(rough.outputs["Color"], bsdf.inputs["Roughness"])
    return mat


def create_action(rig, name, duration, period_frames, pose_fn):
    if rig.animation_data is None:
        rig.animation_data_create()
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    rig.animation_data.action = act
    n = period_frames
    controlled = [b for b in CONTROLLED if b in rig.pose.bones]
    for i in range(n + 1):
        frame = i * (duration * FPS) / n
        pose_fn(rig, i + 1, n)
        for bname in controlled:
            pb = rig.pose.bones[bname]
            pb.keyframe_insert("rotation_quaternion", frame=frame)
        rig.pose.bones[ROOT].keyframe_insert("location", frame=frame)
    # Tots els keyframes amb interpolació suau (Bézier) tret dels bucles.
    try:
        for fc in act.fcurves:
            for kp in fc.keyframe_points:
                kp.interpolation = "BEZIER"
                kp.handle_left_type = "AUTO_CLAMPED"
                kp.handle_right_type = "AUTO_CLAMPED"
    except Exception:
        pass
    return act


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=RAW_PATH)
    arm = next((o for o in bpy.data.objects if o.type == "ARMATURE"), None)
    mesh = next((o for o in bpy.data.objects if o.type == "MESH" and "tripo_node" in o.name), None)
    if arm is None or mesh is None:
        raise RuntimeError("No s'ha trobat l'armadura o la malla del gos a " + RAW_PATH)
    # L'importer de Blender crea una esfera d'ajuda per a la forma d'os: fora.
    for obj in list(bpy.data.objects):
        if obj not in (arm, mesh):
            bpy.data.objects.remove(obj, do_unlink=True)
    for pb in arm.pose.bones:
        pb.custom_shape = None
    arm.name = "DogMutant"
    arm.data.name = "DogMutant"
    mesh.name = "DogMutantMesh"
    mesh.data.name = "DogMutantMesh"
    for p in mesh.data.polygons:
        p.use_smooth = True

    # Material PBR amb textures optimitzades.
    for old in list(mesh.data.materials):
        mesh.data.materials.clear()
    new_mat = make_material()
    mesh.data.materials.append(new_mat)
    for p in mesh.data.polygons:
        p.material_index = 0
    # Purga imatges velles del GLB de Tripo no referenciades.
    for img in list(bpy.data.images):
        if img.users == 0:
            bpy.data.images.remove(img)

    scene = bpy.context.scene
    scene.render.fps = FPS
    # Crea totes les accions.
    acts = {}
    for name, duration, n, fn in ACTIONS:
        acts[name] = create_action(arm, name, duration, n, fn)
        print("ACTION", name, "duration", duration, "keys", n + 1)
    arm.animation_data.action = acts["Idle"]
    scene.frame_start = 0
    scene.frame_end = int(round(3.0 * FPS))
    scene.frame_set(0)
    reset_pose(arm)

    bpy.ops.object.select_all(action="DESELECT")
    arm.select_set(True)
    mesh.select_set(True)
    bpy.context.view_layer.objects.active = arm
    kwargs = dict(
        filepath=OUT_PATH,
        export_format="GLB",
        use_selection=True,
        export_apply=False,
        export_yup=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
        export_animations=True,
        export_animation_mode="ACTIONS",
        export_nla_strips=False,
        export_skins=True,
        export_def_bones=False,
        export_optimize_animation_size=True,
    )
    try:
        bpy.ops.export_scene.gltf(**kwargs)
    except TypeError as exc:
        print("export kwargs retry:", exc)
        for k in ("export_animation_mode", "export_nla_strips", "export_optimize_animation_size", "export_def_bones"):
            kwargs.pop(k, None)
        bpy.ops.export_scene.gltf(**kwargs)
    print("EXPORTED", OUT_PATH, os.path.getsize(OUT_PATH) // 1024, "KB")


if __name__ == "__main__":
    main()
