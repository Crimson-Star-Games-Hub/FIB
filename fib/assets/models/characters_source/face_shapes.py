"""Formes de cara i trets dels personatges com a shape keys dels GLB base.

  python face_shapes.py            # amb el Python de Blender (cal numpy)

Cada forma és una cara sencera (celles, ulls, nas, pòmuls, boca, mandíbula i
orelles), no només una mandíbula més ampla. A sobre hi ha els **trets**
(`Trait*`), que admeten pesos negatius i positius: amb uns quants a l'atzar no hi
ha dues persones iguals encara que comparteixin forma. `TraitAge` és l'edat.

Totes porten les diferències de normals: sense elles, la llum seguia dibuixant
la cara antiga i totes semblaven la mateixa. El camp de deformació és una funció
de la posició, així que celles, pestanyes i barbes es mouen amb la pell, i
s'esvaeix a la línia dels cabells perquè els pentinats continuïn encaixant.

Es pot tornar a executar: substitueix les formes que hi hagi.
"""
import os

import numpy as np

import glb_edit as ge

CHARACTERS = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "characters"))
MESHES = ("Body", "Eyebrows", "Eyelashes", "BeardScruffy", "BeardFull", "BeardMoustache",
          "BeardGoatee", "BeardLong", "BeardMutton")
# Alçades respecte al centre dels ulls (metres): punta del nas, base, boca i mentó.
LANDMARKS = {"male": (-0.036, -0.050, -0.068, -0.104), "female": (-0.026, -0.040, -0.057, -0.088)}
EYE_X = 0.029

# Valors en metres, excepte els acabats en `_w`, que són proporcions. Són variacions
# de gent real: els pòmuls i el buit de la galta no passen d'uns 4 mm, perquè a sobre
# s'hi sumen l'edat i els trets, i la suma també ha de ser una cara plausible.
# `test_character_face.gd` en comprova totes les combinacions.
SHAPES = {
    "FaceOval": dict(jaw_w=-0.04, face_len=0.002, cheekbone=0.0008, nose_w=-0.05, lips=0.0006, eye_open=0.0004),
    "FaceRound": dict(jaw_w=0.035, chin_w=0.05, face_len=-0.007, cheek_full=0.0048, nose_w=0.13, nose_len=-0.002,
                      nose_fwd=-0.0015, tip_up=0.0015, bridge=-0.001, brow_ridge=-0.0015, brow_drop=-0.0015,
                      lips=0.0008, eye_open=0.0006, double_chin=0.004),
    "FaceSquare": dict(jaw_w=0.065, jaw_drop=0.004, chin_w=0.15, chin_fwd=0.0025, brow_ridge=0.0025, brow_drop=0.0015,
                       nose_w=0.08, bridge=0.0008, lips=-0.0006, mouth_w=0.05, eye_open=-0.0004, cheek_full=-0.0005),
    "FaceSharp": dict(jaw_w=-0.08, chin_w=-0.10, chin_down=0.003, chin_fwd=0.003, cheekbone=0.0015, cheek_full=-0.0015,
                      nose_w=-0.11, nose_len=0.002, nose_fwd=0.002, brow_tilt=0.0015, eye_tilt=0.0008,
                      lips=-0.0004, temple=-0.01),
    "FaceLong": dict(face_len=0.010, jaw_w=-0.06, nose_len=0.0035, nose_w=-0.04, nose_fwd=0.001, bridge=0.001,
                     cheek_full=-0.0012, brow_drop=-0.001, eye_tilt=-0.0007, ear_size=0.05, chin_down=0.002, lid=0.0006),
    "FaceDiamond": dict(cheekbone=0.0026, jaw_w=-0.07, chin_w=-0.07, temple=-0.02, cheek_full=-0.0004, nose_w=0.04,
                        bridge=-0.0008, eye_tilt=0.0011, lips=0.0012, brow_tilt=0.0008),
    "FaceAquiline": dict(bridge=0.0038, nose_fwd=0.0025, nose_len=0.0025, nose_w=-0.03, tip_up=-0.0012, brow_ridge=0.002,
                         brow_drop=0.001, chin_fwd=-0.0015, lips=-0.0005, jaw_w=-0.04, eye_deep=0.001, eye_open=-0.0003),
    "FaceGaunt": dict(cheek_full=-0.0036, cheekbone=0.0012, eye_deep=0.0020, temple=-0.025, jaw_w=-0.05, chin_w=-0.03,
                      nose_w=-0.04, nose_len=0.0012, brow_ridge=0.0012, lips=-0.0007, ear_out=0.003, neck_w=-0.05),
    "FaceBroad": dict(cheek_full=0.0022, cheekbone=0.0020, jaw_w=0.055, jaw_drop=0.0015, nose_w=0.22, nose_fwd=0.001,
                      bridge=-0.001, lips=0.0018, mouth_w=0.08, brow_ridge=0.0015, neck_w=0.04,
                      double_chin=0.002, chin_w=0.06),
    "FaceSoft": dict(chin_fwd=-0.003, chin_down=-0.0015, jaw_w=-0.05, tip_up=0.0025, nose_len=-0.002, nose_w=0.02,
                     bridge=-0.0018, eye_open=0.0008, brow_drop=-0.0015, brow_ridge=-0.0018, lips=0.0012,
                     cheek_full=0.002, mouth_w=-0.04, ear_out=0.0015),
}
# Correcció de cada base, sumada a totes les formes: la mandíbula de l'home surt
# més ampla que les temples i, sense això, totes les cares semblen un bloc.
BASE = {"male": dict(jaw_w=-0.06, chin_w=-0.03), "female": {}}
TRAITS = {
    "TraitNose": dict(nose_w=0.15, nose_fwd=0.0025, nose_len=0.0025, bridge=0.0015),
    "TraitNoseTip": dict(tip_up=0.0025, bridge=-0.002, nose_len=-0.001),
    "TraitBrow": dict(brow_ridge=0.003, brow_drop=0.0025, eye_deep=0.001, temple=-0.01),
    "TraitEyes": dict(eye_open=0.0010, eye_tilt=0.0013, lid=-0.0007),
    "TraitMouth": dict(mouth_w=0.09, lips=0.0016, corner=-0.0010),
    "TraitJaw": dict(jaw_w=0.05, chin_w=0.09, chin_down=0.003, chin_fwd=0.0025),
    "TraitCheeks": dict(cheek_full=0.0028, cheekbone=-0.0006, double_chin=0.002),
    "TraitEars": dict(ear_out=0.006, ear_size=0.08),
    # Cap cara és simètrica: es tomba el nas, una cella puja i la boca cau d'un costat.
    "TraitSkew": dict(skew=0.6),
    "TraitAge": dict(jowl=0.0030, cheek_full=-0.0014, eye_deep=0.0020, nose_len=0.0018, tip_up=-0.0014, ear_size=0.08,
                     lid=0.0013, lips=-0.0011, corner=-0.0018, temple=-0.012, double_chin=0.003, brow_drop=0.0012),
}


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def bell(x, center, radius):
    return np.exp(-((x - center) / radius) ** 2)


def displace(pos, eye, gender, p):
    """Desplaçament de cada punt per als paràmetres `p`."""
    tip, base, mouth, chin = LANDMARKS[gender]
    k = lambda name: p.get(name, 0.0)
    x, y, z = pos[:, 0], pos[:, 1] - eye[1], pos[:, 2] - eye[2]
    ax, side = np.abs(x), np.sign(x)
    d = np.zeros_like(pos)
    out = np.stack([x / 0.070, (y + 0.02) / 0.115, (z + 0.055) / 0.080], axis=1)
    out /= np.maximum(np.linalg.norm(out, axis=1, keepdims=True), 1e-6)
    front = smooth(-0.075, -0.015, z)
    face = smooth(-0.115, -0.050, z)
    under = smooth(chin - 0.050, chin - 0.010, y)

    # Mandíbula, mentó i llargada.
    # Comença als pòmuls: si arrenca de cop a mitja galta, hi deixa un esglaó.
    jaw = smooth(0.012, mouth - 0.010, y) * under * face
    d[:, 0] += x * k("jaw_w") * jaw
    d[:, 1] -= k("jaw_drop") * bell(ax, 0.056, 0.020) * bell(y, mouth - 0.012, 0.024) * face
    tipc = bell(ax, 0.0, 0.026) * bell(y, chin, 0.020) * front
    d[:, 0] += x * k("chin_w") * bell(y, chin, 0.022) * bell(ax, 0.012, 0.026) * front
    d[:, 1] -= k("chin_down") * tipc
    d[:, 2] += k("chin_fwd") * tipc
    d[:, 1] -= k("face_len") * np.clip((-y - 0.008) / (-chin - 0.008), 0.0, 1.0) * under * face
    d += out * (k("double_chin") * bell(ax, 0.0, 0.034) * bell(y, chin - 0.016, 0.016) * smooth(-0.085, -0.03, z))[:, None]
    d[:, 0] += x * k("neck_w") * smooth(chin, chin - 0.03, y) * smooth(chin - 0.10, chin - 0.05, y)
    sag = bell(ax, 0.040, 0.020) * bell(y, mouth - 0.020, 0.022) * face
    d[:, 1] -= k("jowl") * sag
    d += out * (k("jowl") * 0.35 * sag)[:, None]

    # Galtes, pòmuls i temples. Campanes amples: amb unes d'estretes, el pòmul era una
    # bola i la galta un forat. El buit es nota davant, no al contorn de la cara.
    cheek = bell(ax, 0.041, 0.022) * bell(y, (base + mouth) * 0.5, 0.030) * (1.0 - 0.45 * smooth(0.046, 0.064, ax))
    d += out * (k("cheek_full") * cheek * face)[:, None]
    d += out * (k("cheekbone") * bell(ax, 0.052, 0.024) * bell(y, -0.020, 0.024) * face)[:, None]
    d[:, 0] += x * k("temple") * bell(y, 0.022, 0.022) * smooth(0.035, 0.055, ax) * smooth(-0.07, -0.02, z)

    # Nas.
    ahead = smooth(0.010, 0.026, z)
    ntip = bell(ax, 0.0, 0.016) * bell(y, tip, 0.016) * ahead
    d[:, 1] -= k("nose_len") * bell(ax, 0.0, 0.019) * bell(y, (tip + base) * 0.5, 0.016) * ahead
    d[:, 2] += k("nose_fwd") * ntip
    d[:, 0] += x * k("nose_w") * bell(ax, 0.013, 0.012) * bell(y, (tip + base) * 0.5 - 0.002, 0.013) * smooth(0.004, 0.018, z)
    d[:, 0] += x * k("nose_w") * 0.5 * bell(ax, 0.006, 0.010) * bell(y, tip * 0.4, 0.014) * ahead
    d[:, 2] += k("bridge") * bell(ax, 0.0, 0.010) * bell(y, tip * 0.42, 0.014) * smooth(0.006, 0.018, z)
    d[:, 1] += k("tip_up") * ntip
    d[:, 2] += k("tip_up") * 0.3 * bell(ax, 0.0, 0.014) * bell(y, base, 0.008) * ahead

    # Celles i ulls.
    ridge = bell(ax, 0.024, 0.026) * bell(y, 0.014, 0.010) * front
    d[:, 2] += k("brow_ridge") * ridge
    brow = bell(ax, 0.030, 0.026) * bell(y, 0.013, 0.009) * front
    d[:, 1] -= k("brow_drop") * brow
    d[:, 1] += k("brow_tilt") * np.clip((ax - 0.028) / 0.020, -1.0, 1.0) * brow
    lid = bell(ax, EYE_X, 0.013) * front
    d[:, 1] += k("eye_open") * lid * (bell(y, 0.0075, 0.0055) - 0.5 * bell(y, -0.0075, 0.005))
    d[:, 1] -= k("lid") * lid * bell(y, 0.0095, 0.0045)
    d[:, 1] += k("eye_tilt") * np.clip((ax - EYE_X) / 0.014, -1.2, 1.2) * bell(ax, EYE_X, 0.022) * bell(y, 0.0, 0.012) * front
    d -= out * (k("eye_deep") * bell(ax, EYE_X - 0.003, 0.016) * bell(y, -0.017, 0.007) * front)[:, None]
    d -= out * (k("eye_deep") * 0.6 * bell(ax, 0.016, 0.007) * bell(y, 0.006, 0.010) * front)[:, None]

    # Boca.
    lips = bell(ax, 0.0, 0.021) * smooth(-0.005, 0.010, z)
    rel = (y - mouth) / 0.008
    d[:, 1] += k("lips") * np.clip(rel, -1.2, 1.2) * bell(y, mouth, 0.012) * lips
    d[:, 2] += k("lips") * 1.1 * bell(y, mouth, 0.009) * lips
    d[:, 0] += x * k("mouth_w") * bell(y, mouth, 0.013) * bell(ax, 0.018, 0.018) * front
    d[:, 1] += k("corner") * bell(ax, 0.026, 0.009) * bell(y, mouth, 0.010) * front

    # Orelles, sense el crani del voltant: la pell sortiria entre els cabells.
    ear = smooth(0.064, 0.074, ax) * smooth(-0.130, -0.110, z) * smooth(-0.020, -0.040, z) * smooth(0.052, 0.036, np.abs(y + 0.014))
    d[:, 0] += side * k("ear_out") * ear * np.clip((-z - 0.045) / 0.06, 0.0, 1.0)
    d[:, 1] += k("ear_size") * (y - 0.002) * ear
    d[:, 2] += k("ear_size") * (z + 0.055) * ear

    # Asimetria.
    s = k("skew")
    if s:
        d[:, 0] += s * 0.0026 * bell(ax, 0.0, 0.018) * bell(y, tip, 0.020) * ahead
        d[:, 1] += s * 0.0020 * side * brow
        d[:, 1] += s * 0.0018 * np.clip(x / 0.022, -1.0, 1.0) * bell(y, mouth, 0.016) * front
        d[:, 0] += s * 0.0030 * bell(ax, 0.0, 0.040) * smooth(mouth, chin, y) * under * front
        d[:, 1] += s * 0.0009 * side * lid * bell(y, 0.006, 0.007)

    # Els cabells no es deformen: res no es mou de la línia de naixement enllà.
    d *= (1.0 - smooth(0.040, 0.066, y))[:, None]
    d[y < chin - 0.11] = 0.0
    d[np.abs(d).max(axis=1) < 2e-6] = 0.0
    return d


def with_base(p, gender):
    extra = BASE[gender]
    return {**p, **{name: p.get(name, 0.0) + value for name, value in extra.items()}}


def inject(gender):
    path = os.path.join(CHARACTERS, "base_%s.glb" % gender)
    j, b = ge.load_glb(path)
    nodes, chunks = ge.mesh_nodes(j), [bytes(b)]
    eyes = ge.read(j, b, j["meshes"][nodes["Eyes"]["mesh"]]["primitives"][0]["attributes"]["POSITION"]).astype(float)
    eye = (eyes.min(axis=0) + eyes.max(axis=0)) * 0.5
    keys = {**{name: with_base(p, gender) for name, p in SHAPES.items()}, **TRAITS}
    for name in MESHES:
        if name not in nodes:
            continue
        mesh = j["meshes"][nodes[name]["mesh"]]
        prim = mesh["primitives"][0]
        pos = ge.read(j, b, prim["attributes"]["POSITION"]).astype(float)
        tris = ge.read(j, b, prim["indices"]).reshape(-1, 3).astype(int)
        flat = ge.vertex_normals(pos, tris)
        names = mesh.setdefault("extras", {}).get("targetNames", [])
        kept = [i for i, n in enumerate(names) if not n.startswith(("Face", "Trait"))]
        targets = [prim["targets"][i] for i in kept]
        # Godot demana les mateixes matrius a totes les shape keys d'una malla.
        for t in targets:
            if "NORMAL" not in t:
                delta = ge.read_target(j, b, t["POSITION"])
                t["NORMAL"] = ge.add_sparse(j, chunks, np.zeros_like(delta))
        for p in keys.values():
            delta = displace(pos, eye, gender, p)
            target = {"POSITION": ge.add_sparse(j, chunks, delta)}
            turn = ge.vertex_normals(pos + delta, tris) - flat if name == "Body" else np.zeros_like(delta)
            target["NORMAL"] = ge.add_sparse(j, chunks, turn, 2e-3)
            targets.append(target)
        prim["targets"] = targets
        mesh["extras"]["targetNames"] = [names[i] for i in kept] + list(keys)
        mesh["weights"] = [0.0] * len(targets)
    ge.save_glb(path, j, ge.compact(j, b"".join(chunks)))
    print("CARES", gender, "%d formes, %d trets" % (len(SHAPES), len(TRAITS)))


if __name__ == "__main__":
    for g in LANDMARKS:
        inject(g)
